export enum meowBlockType {
  TEXT = 0,
  INDEX = 1,
  EXT = 2,
  BARE_NAME = 3,
}

export enum bareNameCase {
  ORIGINAL = 0,
  UPPER = 1,
  LOWER = 2,
}

@ObservedV2
export class meowNameBlock {
  @Trace type: meowBlockType;
  @Trace textContent: string;
  @Trace indexStartFromZero: boolean = true;
  @Trace bareNameCaseMode: bareNameCase = bareNameCase.ORIGINAL;

  constructor(type: meowBlockType, text: string = '') {
    this.type = type;
    this.textContent = text;
  }
}