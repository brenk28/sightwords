import { useCallback, useRef, useState, useEffect } from 'react';

export interface SpeechSettings {
  enabled: boolean;
  rate: number;
  pitch: number;
  volume: number;
  voice?: string;
}

export interface UseSpeechReturn {
  speak: (text: string) => Promise<void>;
  stop: () => void;
  isSpeaking: boolean;
  isSupported: boolean;
  voices: SpeechSynthesisVoice[];
  settings: SpeechSettings;
  updateSettings: (settings: Partial<SpeechSettings>) => void;
}

const DEFAULT_SETTINGS: SpeechSettings = {
  enabled: true,
  rate: 0.8, // Slightly slower for learning
  pitch: 1.0,
  volume: 0.8, // Slightly lower than max
  voice: undefined, // Will use default system voice
};

// Import Capacitor TTS at module level for better performance
let TextToSpeech: any = null;
let isCapacitorNative = false;

// Check if running on Capacitor native platform
const checkCapacitorPlatform = () => {
  const capacitor = (globalThis as any).Capacitor;
  return typeof capacitor !== 'undefined' &&
         typeof capacitor.getPlatform === 'function' &&
         capacitor.getPlatform() !== 'web';
};

// Initialize native TTS plugin if available
const initializeNativeTTS = async () => {
  try {
    isCapacitorNative = checkCapacitorPlatform();

    if (isCapacitorNative) {
      const ttsModule = await import('@capacitor-community/text-to-speech');
      TextToSpeech = ttsModule.TextToSpeech;
      console.log('Native TTS plugin loaded successfully');
      return true;
    }
  } catch (err) {
    console.warn('Native TTS plugin not available:', err);
    isCapacitorNative = false;
  }
  return false;
};

// Initialize TTS on module load
if (typeof window !== 'undefined') {
  initializeNativeTTS();
}

export const useSpeech = (initialSettings?: Partial<SpeechSettings>): UseSpeechReturn => {
  const [isSpeaking, setIsSpeaking] = useState(false);
  const [isSupported, setIsSupported] = useState(false);
  const [voices, setVoices] = useState<SpeechSynthesisVoice[]>([]);
  const [settings, setSettings] = useState<SpeechSettings>({
    ...DEFAULT_SETTINGS,
    ...initialSettings,
  });

  const currentUtterance = useRef<SpeechSynthesisUtterance | null>(null);
  const isMountedRef = useRef(true);

  // Check for support and load voices
  useEffect(() => {
    isMountedRef.current = true;

    const checkSupport = async () => {
      // Re-check Capacitor platform in case it wasn't ready during module load
      if (!isCapacitorNative && checkCapacitorPlatform()) {
        await initializeNativeTTS();
      }

      // Check if either native TTS or Web Speech API is available
      const webSupported = typeof window !== 'undefined' &&
                          'speechSynthesis' in window &&
                          'SpeechSynthesisUtterance' in window;

      setIsSupported(isCapacitorNative || webSupported);

      // Only load web voices if not on native platform
      if (!isCapacitorNative && webSupported) {
        const loadVoices = () => {
          const availableVoices = speechSynthesis.getVoices();
          console.log('Web voices loaded:', availableVoices.length);
          if (isMountedRef.current) {
            setVoices(availableVoices);
          }
        };

        // Load voices immediately
        loadVoices();

        // Firefox/Chromium detection and handling
        const isFirefox = /firefox/i.test(navigator.userAgent);
        const isChromium = /chromium/i.test(navigator.userAgent);

        if (isFirefox || isChromium) {
          // Use timeout approach for these browsers
          [50, 100, 250, 500, 1000].forEach(delay => {
            setTimeout(loadVoices, delay);
          });
        } else {
          // Standard event for other browsers
          if (speechSynthesis.onvoiceschanged !== undefined) {
            speechSynthesis.onvoiceschanged = loadVoices;
          }
        }

        // Warm-up the speech engine
        setTimeout(() => {
          try {
            speechSynthesis.cancel();
            const warmupUtterance = new SpeechSynthesisUtterance('');
            warmupUtterance.volume = 0;
            speechSynthesis.speak(warmupUtterance);
            speechSynthesis.cancel();
            console.log('Web speech engine warm-up completed');
          } catch (error) {
            console.warn('Speech engine warm-up failed:', error);
          }
        }, 100);
      }
    };

    checkSupport();

    return () => {
      isMountedRef.current = false;
    };
  }, []);

  const speak = useCallback(async (text: string): Promise<void> => {
    if (!isSupported || !settings.enabled || !text.trim()) {
      return;
    }

    // Native TTS implementation (Capacitor)
    if (isCapacitorNative && TextToSpeech) {
      try {
        setIsSpeaking(true);

        // Stop any currently playing speech
        await TextToSpeech.stop().catch(() => {});

        // Prepare speak options with correct parameter types
        const speakOptions: any = {
          text: text.trim(),
          lang: 'en-US', // Use proper language code
          rate: settings.rate,
          pitch: settings.pitch,
          volume: settings.volume,
          queueStrategy: 0, // Flush strategy (stop current and play new)
        };

        // Note: Voice selection on native platforms would require:
        // 1. Getting supported voices with getSupportedVoices()
        // 2. Finding the voice index
        // 3. Passing the numeric index
        // For now, we'll use the default voice which works reliably

        console.log('Speaking with native TTS:', text, speakOptions);

        await TextToSpeech.speak(speakOptions);

        if (isMountedRef.current) {
          setIsSpeaking(false);
        }

        return;
      } catch (err) {
        console.error('Native TTS error:', err);
        if (isMountedRef.current) {
          setIsSpeaking(false);
        }
        // Don't fall back to web speech on error - just fail gracefully
        throw err;
      }
    }

    // Web Speech API implementation (fallback)
    try {
      // Cancel any pending or speaking utterances
      if (speechSynthesis.speaking || speechSynthesis.pending) {
        speechSynthesis.cancel();
      }

      // Wait for voices if needed
      let availableVoices = speechSynthesis.getVoices();
      if (availableVoices.length === 0) {
        console.log('Waiting for voices to load...');
        for (let i = 0; i < 20; i++) {
          await new Promise(resolve => setTimeout(resolve, 50));
          availableVoices = speechSynthesis.getVoices();
          if (availableVoices.length > 0) break;
        }
        if (isMountedRef.current) {
          setVoices(availableVoices);
        }
      }

      const utterance = new SpeechSynthesisUtterance(text);
      currentUtterance.current = utterance;

      // Apply settings
      utterance.rate = settings.rate;
      utterance.pitch = settings.pitch;
      utterance.volume = settings.volume;

      // Set voice
      let selectedVoice = null as SpeechSynthesisVoice | null;
      if (settings.voice && availableVoices.length > 0) {
        selectedVoice = availableVoices.find(voice => voice.name === settings.voice) || null;
      }

      // Fallback to English voice if none selected
      if (!selectedVoice && availableVoices.length > 0) {
        selectedVoice = availableVoices.find(voice =>
          voice.lang.toLowerCase().startsWith('en')
        ) || availableVoices[0];
      }

      if (selectedVoice) {
        utterance.voice = selectedVoice;
        utterance.lang = selectedVoice.lang;
        console.log('Using voice:', selectedVoice.name, 'lang:', selectedVoice.lang);
      } else {
        utterance.lang = navigator.language || 'en-US';
        console.log('Using default browser voice, lang:', utterance.lang);
      }

      // Event handlers
      utterance.onstart = () => {
        if (isMountedRef.current) {
          setIsSpeaking(true);
        }
        console.log('Web speech started:', text);
      };

      utterance.onend = () => {
        if (isMountedRef.current) {
          setIsSpeaking(false);
          currentUtterance.current = null;
        }
        console.log('Web speech ended:', text);
      };

      utterance.onerror = (event) => {
        if (isMountedRef.current) {
          setIsSpeaking(false);
          currentUtterance.current = null;
        }
        console.error('Web speech error:', event);
      };

      // Speak the text
      console.log('Speaking with web speech:', text);
      speechSynthesis.speak(utterance);
    } catch (error) {
      if (isMountedRef.current) {
        setIsSpeaking(false);
        currentUtterance.current = null;
      }
      console.error('Web speech API error:', error);
      throw error;
    }
  }, [isSupported, settings]);

  const stop = useCallback(async () => {
    if (!isSupported) return;

    if (isCapacitorNative && TextToSpeech) {
      try {
        await TextToSpeech.stop();
        if (isMountedRef.current) {
          setIsSpeaking(false);
        }
      } catch (err) {
        console.warn('Failed to stop native TTS:', err);
      }
      return;
    }

    // Web Speech API stop
    if (speechSynthesis.speaking || speechSynthesis.pending) {
      speechSynthesis.cancel();
      if (isMountedRef.current) {
        setIsSpeaking(false);
        currentUtterance.current = null;
      }
    }
  }, [isSupported]);

  const updateSettings = useCallback((newSettings: Partial<SpeechSettings>) => {
    setSettings(prev => ({ ...prev, ...newSettings }));
  }, []);

  // Auto-stop when app is backgrounded
  useEffect(() => {
    const handleVisibilityChange = () => {
      if (document.hidden) {
        stop();
      }
    };

    document.addEventListener('visibilitychange', handleVisibilityChange);
    return () => document.removeEventListener('visibilitychange', handleVisibilityChange);
  }, [stop]);

  return {
    speak,
    stop,
    isSpeaking,
    isSupported,
    voices,
    settings,
    updateSettings,
  };
};
