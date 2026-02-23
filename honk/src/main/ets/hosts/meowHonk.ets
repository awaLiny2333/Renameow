import { meowBlockType, meowCaseMode, meowDataMode, meowNameBlock } from './meowNameBlock';
import { meowFile, meowFileStatus } from './meowFile';
import { fileIo } from '@kit.CoreFileKit';
import { meow, meowLevel } from '../catstypicalframework/utils/catsLogger';
import { addUnitsToSizeBytes, path_2_uri, pickDirectory } from '../catstypicalframework/utils/storage';
import { Configuration } from '@kit.ArkUI';

export enum submitRenameResult {
  SUCCEED = 0,
  DUPLICATED_NAME = 1,
}

@ObservedV2
export class meowHonk {
  @Trace debugOutput: string = '';
  // App
  @Trace blocks: meowNameBlock[] = [
    new meowNameBlock(meowBlockType.INDEX),
    // new meowNameBlock(meowBlockType.TEXT, '_'),
    // new meowNameBlock(meowBlockType.BARE_NAME),
    // new meowNameBlock(meowBlockType.TEXT, '_'),
    // new meowNameBlock(meowBlockType.SIZE),
    new meowNameBlock(meowBlockType.TEXT, '.'),
    new meowNameBlock(meowBlockType.EXT)
  ];
  @Trace files: meowFile[] = [];
  authorizedFolderUris: string[] = [];

  private buildOneFileName(fileIdx: number) {
    const deviceLocale = `${Configuration.getLocale().language}-${Configuration.getLocale().countryOrRegion}`;
    meow(`Device Locale: ${deviceLocale}`, 'buildOneFileName', meowLevel.INFO);
    let f = this.files[fileIdx];
    let newFileNameBlocks: string[] = [];
    for (let woof = 0; woof < this.blocks.length; woof++) {
      const b = this.blocks[woof];
      let thisPart: string = '';
      // Put this part
      if (b.type == meowBlockType.TEXT) {
        thisPart = b.textContent;
      } else if (b.type == meowBlockType.INDEX) {
        thisPart = (fileIdx * b.indexStepLength + b.indexStart).toString();
      } else if (b.type == meowBlockType.EXT) {
        thisPart = f.originalExtensionName;
      } else if (b.type == meowBlockType.BARE_NAME) {
        thisPart = f.originalBareName;
      } else if (b.type == meowBlockType.SIZE) {
        const fSize = f.fileStat?.size || -1;
        const useDecimal = b.dataMode == meowDataMode.BYTES_1000;
        thisPart = addUnitsToSizeBytes(fSize, useDecimal, b.dataDecimalPlaces, b.connector);
      } else if (b.type == meowBlockType.REGEX) {
        const sign = b.regexSign;
        const exp = b.textContent;
        try {
          // Match mode
          const matchResult = f.originalFullName.match(new RegExp(exp, sign));
          if (matchResult) {
            thisPart = matchResult[0];
          }

          if (b.regexIsReplaceMode) {
            // Replace mode
            const formatted = thisPart.replace(new RegExp(exp, sign), b.regexReplacePattern);
            thisPart = formatted;
            meow(`const formatted = "${thisPart}".replace(new RegExp("${exp}", "${sign}"), "${b.regexReplacePattern}"); Result is ${formatted}`, 'buildOneFileName', meowLevel.INFO);
          } else {
            meow(`const matchResult = "${f.originalFullName}".match(new RegExp("${exp}", "${sign}")); Result is ${matchResult}`, 'buildOneFileName', meowLevel.INFO);
          }

        } catch (e) {
          meow(`const matchResult = "${f.originalFullName}".match(new RegExp("${exp}", "${sign}")); Failed: ${e}`, 'buildOneFileName', meowLevel.WARN);
        }
      } else if (b.type == meowBlockType.MTIME) {
        const d = new Date(f.fileStat!.mtime * 1000);
        thisPart = d.toLocaleTimeString(deviceLocale).replaceAll(/[: ]/g, b.connector);
      } else if (b.type == meowBlockType.CTIME) {
        const d = new Date(f.fileStat!.ctime * 1000);
        thisPart = d.toLocaleTimeString(deviceLocale).replaceAll(/[: ]/g, b.connector);
      } else if (b.type == meowBlockType.MDATE) {
        const d = new Date(f.fileStat!.mtime * 1000);
        thisPart = d.toLocaleDateString(deviceLocale).replaceAll(/[/]/g, b.connector);
      } else if (b.type == meowBlockType.CDATE) {
        const d = new Date(f.fileStat!.ctime * 1000);
        thisPart = d.toLocaleDateString(deviceLocale).replaceAll(/[/]/g, b.connector);
      }
      // Text case
      thisPart = meowHonk.addCase(thisPart, b.caseMode);
      newFileNameBlocks.push(thisPart!);
    }
    return newFileNameBlocks.join('');
  }

  refresh() {
    for (let index = 0; index < this.files.length; index++) {
      let resultName = '';
      try {
        resultName = this.buildOneFileName(index);
      } catch (e) {
        meow(`resultName = this.buildOneFileName(${index}); Failed: ${e}`, 'meowHonk][refresh', meowLevel.ERROR);
      }
      this.files[index].resultName = resultName;
    }
  }

  async submitRename() {
    // Check
    if (hasDuplicateResultName(this.files)) {
      return submitRenameResult.DUPLICATED_NAME;
    }

    // Authorization
    const needFolders = getUniqueByResultName(this.files);
    for (let index = 0; index < needFolders.length; index++) {
      const folderUri = path_2_uri(needFolders[index]);
      if (!this.authorizedFolderUris.includes(folderUri)) {
        const result = await pickDirectory(folderUri);
        meow(`Asking for authorization in folder [${folderUri}], got [${result}] as result.`, 'submitRename', meowLevel.WARN);
        if (result == folderUri) {
          this.authorizedFolderUris.push(folderUri);
        }
      }
    }

    // Pre Action Action
    for (let index = 0; index < this.files.length; index++) {
      let f = this.files[index];
      const tempNewFilePath = f.folderPath + '/' + Date.now().toString() + '_' + index.toString();

      try {
        await fileIo.rename(f.path, tempNewFilePath);
        f.path = tempNewFilePath;
        f.originalFullName = f.resultName;
        f.operationStatus = meowFileStatus.SUCCESS;
      } catch (e) {
        meow(`fileIo.renameSync(${f.path}, ${tempNewFilePath}) Failed: ${e}`, 'submitRename][pre', meowLevel.ERROR);
        if ((e as BusinessError).code == 13900001) {
          f.operationStatus = meowFileStatus.UNAUTHORIZED;
        } else {
          f.operationStatus = meowFileStatus.ERROR;
        }
      }
    }

    // Action
    for (let index = 0; index < this.files.length; index++) {
      let f = this.files[index];
      const newFilePath = f.folderPath + '/' + f.resultName;

      try {
        await fileIo.rename(f.path, newFilePath);
        f.path = newFilePath;
        f.originalFullName = f.resultName;
        f.operationStatus = meowFileStatus.SUCCESS;
      } catch (e) {
        meow(`fileIo.renameSync(${f.path}, ${newFilePath}) Failed: ${e}`, 'submitRename', meowLevel.ERROR);
        if ((e as BusinessError).code == 13900001) {
          f.operationStatus = meowFileStatus.UNAUTHORIZED;
        } else {
          f.operationStatus = meowFileStatus.ERROR;
        }
      }
    }

    this.refresh();
    return submitRenameResult.SUCCEED;
  }

  addFiles(r: string[]) {
    for (let index = 0; index < r.length; index++) {
      const filePath = r[index];

      // Check duplicated
      let duplicated = false;
      for (let index = 0; index < this.files.length; index++) {
        if (this.files[index].path == filePath) {
          duplicated = true;
          break;
        }
      }
      if (duplicated) {
        continue;
      }

      // Push
      this.files.push(new meowFile(filePath))
    }

    this.refresh();
  }

  static addCase(thisPart: string, caseMode: meowCaseMode) {
    if (caseMode == meowCaseMode.UPPER) {
      return thisPart.toUpperCase();
    } else if (caseMode == meowCaseMode.LOWER) {
      return thisPart.toLowerCase();
    }
    return thisPart;
  }
}

/**
 * 检测 meowFile 数组中是否有重复的 resultName
 * @param arr - meowFile 对象数组
 * @returns 存在重复的 resultName 返回 true，否则返回 false
 * @author DeepSeek Web @ Feb 23 2026
 */
function hasDuplicateResultName(arr: meowFile[]): boolean {
  const seen = new Set<string>();
  for (const item of arr) {
    if (seen.has(item.resultName)) {
      return true; // 发现重复 resultName
    }
    seen.add(item.resultName);
  }
  return false;
}

/**
 * 根据 folderPath 去重，返回新的不重复数组
 * @param arr - meowFile 对象数组
 * @returns 去重后的新数组
 * @author DeepSeek Web @ Feb 23 2026
 */
function getUniqueByResultName(arr: meowFile[]): string[] {
  const seen = new Set<string>();
  const unique: string[] = [];

  for (const item of arr) {
    if (!seen.has(item.folderPath)) {
      seen.add(item.folderPath);
      unique.push(item.folderPath);
    }
  }

  return unique;
}