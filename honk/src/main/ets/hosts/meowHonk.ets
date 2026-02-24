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
        thisPart = timeFormatter(d, b.dateTimeCustomFormat, b.textContent, b.dateFixedLength);
      } else if (b.type == meowBlockType.CTIME) {
        const d = new Date(f.fileStat!.ctime * 1000);
        thisPart = timeFormatter(d, b.dateTimeCustomFormat, b.textContent, b.dateFixedLength);
      } else if (b.type == meowBlockType.MDATE) {
        const d = new Date(f.fileStat!.mtime * 1000);
        thisPart = dateFormatter(d, b.dateTimeCustomFormat, b.textContent, b.dateFixedLength);
      } else if (b.type == meowBlockType.CDATE) {
        const d = new Date(f.fileStat!.ctime * 1000);
        thisPart = dateFormatter(d, b.dateTimeCustomFormat, b.textContent, b.dateFixedLength);
      }
      // Text case
      thisPart = meowHonk.addCase(thisPart, b.caseMode);
      newFileNameBlocks.push(thisPart!);
    }
    return newFileNameBlocks.join('');
  }

  refresh() {
    for (let index = 0; index < this.files.length; index++) {
      try {
        let resultName = this.buildOneFileName(index);
        this.files[index].resultName = resultName;
      } catch (e) {
        meow(`resultName = this.buildOneFileName(${index}); Failed: ${e}`, 'meowHonk][refresh', meowLevel.ERROR);
      }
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
      const tempNewFilePath = f.path + '_' + Date.now().toString() + '_' + index.toString();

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

/**
 * 格式化日期对象为字符串。
 *
 * @param d - 要格式化的日期对象。
 * @param dateCustomFormat - 是否使用自定义格式。如果为 true，则使用 textContent 参数作为格式模板；否则使用默认的 '$y-$m-$d' 格式。
 * @param textContent - 自定义格式字符串，可以包含占位符 '$y'（年份）、'$m'（月份）、'$d'（日期）。仅在 dateCustomFormat 为 true 时有效。
 * @param dateFixedLength - 是否将月份和日期格式化为固定两位长度。如果为 true，则月份和日期不足两位时补前导零。
 * @returns 格式化后的日期字符串。
 *
 * @example
* // 返回 "2026-2-3"
 * dateFormatter(new Date(2026, 1, 3), false, '', false);
 *
 * @example
* // 返回 "2026-02-03"
 * dateFormatter(new Date(2026, 1, 3), false, '', true);
 *
 * @example
* // 返回 "Year: 2026, Month: 02, Day: 03"
 * dateFormatter(new Date(2026, 1, 3), true, 'Year: $y, Month: $m, Day: $d', true);
 *
 * @author DeepSeek Web @ Feb 24 2026
 */
function dateFormatter(d: Date, dateCustomFormat: boolean, textContent: string, dateFixedLength: boolean) {
  let year = d.getFullYear().toString();
  let month = (d.getMonth() + 1).toString();
  let day = d.getDate().toString();

  if (dateFixedLength) {
    month = month.padStart(2, '0');
    day = day.padStart(2, '0');
    // 年份通常是四位，无需补零；若需固定四位年份，可取消下一行的注释
    // year = year.padStart(4, '0');
  }

  const format = dateCustomFormat ? textContent : '$y-$m-$d';
  return format.replaceAll('$y', year).replaceAll('$m', month).replaceAll('$d', day);
}

function timeFormatter(d: Date, timeCustomFormat: boolean, textContent: string, timeFixedLength: boolean) {
  let hours = d.getHours().toString(); // 24小时制
  let minutes = d.getMinutes().toString();
  let seconds = d.getSeconds().toString();

  if (timeFixedLength) {
    hours = hours.padStart(2, '0');
    minutes = minutes.padStart(2, '0');
    seconds = seconds.padStart(2, '0');
  }

  const format = timeCustomFormat ? textContent : '$h:$m:$s';
  return format.replaceAll('$h', hours).replaceAll('$m', minutes).replaceAll('$s', seconds);
}