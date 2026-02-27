export enum meowBlockType {
  TEXT = 0,
  INDEX = 1,
  EXT = 2,
  BARE_NAME = 3,
  SIZE = 4,
  REGEX = 5,
  MTIME = 6,
  CTIME = 7,
  MDATE = 8,
  CDATE = 9,
}

export enum meowCaseMode {
  ORIGINAL = 0,
  UPPER = 1,
  LOWER = 2,
}

export enum meowDataMode {
  BYTES_1024 = 0,
  BYTES_1000 = 1,
}

@ObservedV2
export class meowNameBlock {
  @Trace type: meowBlockType;
  @Trace textContent: string;
  @Trace indexStart: number = 0;
  @Trace indexStepLength: number = 1;
  @Trace caseMode: meowCaseMode = meowCaseMode.ORIGINAL;
  @Trace dataMode: meowDataMode = meowDataMode.BYTES_1000;
  @Trace dataDecimalPlaces: number = 2;
  @Trace connector: string = '';
  @Trace regexIsReplaceMode: boolean = false;
  @Trace regexSign: string = '';
  @Trace regexReplacePattern: string = '';
  @Trace dateTimeCustomFormat: boolean = false;
  @Trace dateFixedLength: boolean = true;
  // Info
  static textTypes = [meowBlockType.BARE_NAME, meowBlockType.TEXT, meowBlockType.EXT, meowBlockType.REGEX, meowBlockType.MTIME, meowBlockType.CTIME];
  static timeTypes = [meowBlockType.MTIME, meowBlockType.CTIME];
  static dateTypes = [meowBlockType.MDATE, meowBlockType.CDATE];

  constructor(type: meowBlockType, text: string = '') {
    this.type = type;
    this.textContent = text;
  }

  /**
   * Create a clone of a meowNameBlock object.
   * @param from The meowNameBlock.
   * @returns A new meowNameBlock.
   * */
  static duplicate(from: meowNameBlock) {
    let clone = new meowNameBlock(from.type, from.textContent);
    clone.indexStart = from.indexStart;
    clone.indexStepLength = from.indexStepLength;
    clone.caseMode = from.caseMode;
    clone.dataMode = from.dataMode;
    clone.dataDecimalPlaces = from.dataDecimalPlaces;
    clone.connector = from.connector;
    clone.regexIsReplaceMode = from.regexIsReplaceMode;
    clone.regexSign = from.regexSign;
    clone.regexReplacePattern = from.regexReplacePattern;
    return clone;
  }
}