import { sightWords, type SightWords, type InsertSightWords, type UpdateSightWords } from "@shared/schema";

export interface IStorage {
  getSightWords(userId: string): Promise<SightWords | undefined>;
  createSightWords(data: InsertSightWords): Promise<SightWords>;
  updateSightWords(userId: string, data: UpdateSightWords): Promise<SightWords | undefined>;
}

export class MemStorage implements IStorage {
  private sightWords: Map<string, SightWords>;
  currentId: number;

  constructor() {
    this.sightWords = new Map();
    this.currentId = 1;
  }

  async getSightWords(userId: string): Promise<SightWords | undefined> {
    return this.sightWords.get(userId);
  }

  async createSightWords(data: InsertSightWords): Promise<SightWords> {
    const id = this.currentId++;
    const record: SightWords = {
      id,
      words: data.words,
      randomOrder: data.randomOrder ?? false,
      autoAdvance: data.autoAdvance ?? false,
      speechEnabled: data.speechEnabled ?? true,
      speechRate: data.speechRate ?? "0.8",
      speechPitch: data.speechPitch ?? "1.0",
      speechVoice: data.speechVoice ?? null,
      userId: data.userId ?? "default",
    };
    this.sightWords.set(record.userId, record);
    return record;
  }

  async updateSightWords(userId: string, data: UpdateSightWords): Promise<SightWords | undefined> {
    const existing = this.sightWords.get(userId);
    
    if (!existing) {
      return undefined;
    }

    const updated: SightWords = {
      ...existing,
      ...data
    };

    this.sightWords.set(userId, updated);
    return updated;
  }
}

// Initialize with default words - using the user's requested word list
const defaultWords = [
  'a','and','away','big','blue','can','come','down','find','for','funny','go','help','here','I','in','is','it','jump','little','look','make','me','my','not','one','play','red','run','said','see','the','three','to','two','up','we','where','yellow','you','all','am','are','at','ate','be','black','brown','but','came','did','do','eat','four','get','good','have','he','into','like','must','new','no','now','on','our','out','please','pretty','ran','ride','saw','say','she','so','soon','that','there','they','this','too','under','want','was','well','went','what','white','who','will','with','yes','after','again','an','any','as','ask','by','could','every','fly','from','give','going','had','has','her','him','his','how','just','know','let','live','may','of','old','once','open','over','put','round','some','stop','take','thank','them','then','think','walk','were','when'
];

export const storage = new MemStorage();

// Initialize default sight words for the default user
storage.createSightWords({
  userId: "default",
  words: defaultWords,
  randomOrder: false,
  autoAdvance: false,
  speechEnabled: true,
  speechRate: "0.8",
  speechPitch: "1.0",
  speechVoice: undefined
});
