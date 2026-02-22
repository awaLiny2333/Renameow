export enum meowFileStatus {
  READY = 0,
  SUCCESS = 1,
  UNAUTHORIZED = 2,
  ERROR = 3
}

@ObservedV2
export class meowFile {
  // Info
  @Trace path: string;
  @Trace folderPath: string;
  @Trace originalFullName: string;
  @Trace originalBareName: string;
  @Trace originalExtensionName: string;
  @Trace resultName: string = '';
  // Use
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
  }
}