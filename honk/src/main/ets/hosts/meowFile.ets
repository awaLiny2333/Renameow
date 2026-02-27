import { fileIo } from '@kit.CoreFileKit';
import { meow, meowLevel } from '../catstypicalframework/utils/catsLogger';

export enum meowFileStatus {
  READY = 0,
  PROCESSING = 1,
  SUCCESS = 2,
  UNAUTHORIZED = 3,
  ERROR = 4,
}

@ObservedV2
export class meowFile {
  // Info
  @Trace path: string;
  @Trace folderPath: string;
  @Trace originalFullName: string;
  @Trace originalBareName: string;
  @Trace originalExtensionName: string;
  @Trace size: number = -1;
  @Trace ctime: number = 0;
  @Trace mtime: number = 0;
  // Use
  @Trace resultName: string = '';
  @Trace operationStatus: meowFileStatus = meowFileStatus.READY;

  constructor(path: string) {
    this.path = path;

    // Path
    const pathSplit = this.path.split('/');
    this.originalFullName = pathSplit[pathSplit.length-1];
    this.folderPath = this.path.substring(0, this.path.length - (this.originalFullName.length) - 1);

    // Extension Name
    const nameSplit = this.originalFullName.split('.');
    if (nameSplit.length == 1) {
      this.originalExtensionName = '';
    } else {
      this.originalExtensionName = nameSplit[nameSplit.length-1];
    }

    // Bare name
    let bareName = this.originalFullName.substring(0, this.originalFullName.length - (this.originalExtensionName.length));
    if (bareName.endsWith('.')) {
      bareName = bareName.substring(0, bareName.length - 1);
    }
    this.originalBareName = bareName;

    // File info
    try {
      const fileStat = fileIo.statSync(path);
      this.size = fileStat.size;
      this.ctime = fileStat.ctimeNs ? Number(fileStat.ctimeNs / 1000000n) : fileStat.ctime * 1000;
      this.mtime = fileStat.mtimeNs ? Number(fileStat.mtimeNs / 1000000n) : fileStat.mtime * 1000;
    } catch (e) {
      meow(`const fileStat = fileIo.statSync(path); Failed: ${e}`, 'meowFile', meowLevel.ERROR);
    }
  }
}