import { meowBlockType, meowCaseMode, meowDataMode, meowNameBlock } from './meowNameBlock';
import { meowFile, meowFileStatus } from './meowFile';
import { fileIo } from '@kit.CoreFileKit';
import { meow, meowLevel } from '../catstypicalframework/utils/catsLogger';
import { addUnitsToSizeBytes, path_2_uri, pickDirectory } from '../catstypicalframework/utils/storage';
import { purifyObject, realRefreshAsync } from './fileNameBuilder';

export enum submitRenameStatus {
  SUCCEED = 0,
  DUPLICATED_NAME = 1,
  WAITING_FOR_NAMES = 2,
}

export interface submitRenameResult {
  status: submitRenameStatus,
  duplicatedNames?: number[][]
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
  @Trace duplicatedNames: number[][] = [];
  @Trace files: meowFile[] = [];
  pureFiles: meowFile[] = [];
  isNamesReady: boolean = true;
  authorizedFolderUris: string[] = [];

  async requestRefresh() {
    if (!this.isNamesReady) {
      meow(`Refresh REJECTED. Another task running.`, 'meowHonk][requestRefresh', meowLevel.WARN);
      return;
    }
    if (this.files.length == 0) {
      meow(`Refresh REJECTED. Files is empty.`, 'meowHonk][requestRefresh', meowLevel.WARN);
      return;
    }
    const t0 = Date.now();
    this.isNamesReady = false;
    return realRefreshAsync(this.pureFiles, purifyObject(this.blocks) as meowNameBlock[]) // 真没招了 :O
      .then((result) => {
        meow(`Received result (${Date.now() - t0} ms)`, 'meowHonk][requestRefresh', meowLevel.INFO);
        if (result) {
          // Written by DeepSeek Web @ Feb 27 2026
          const files = this.files; // 缓存 this.files
          let idx = 0;
          const outerLen = result.length;
          for (let i = 0; i < outerLen; i++) {
            const inner = result[i];
            const innerLen = inner.length;
            for (let j = 0; j < innerLen; j++) {
              files[idx].resultName = inner[j];
              idx++;
            }
          }
        }
        this.isNamesReady = true;
        meow(`Refresh OK! (${Date.now() - t0} ms)`, 'meowHonk][requestRefresh', meowLevel.INFO);
        return;
      })
  }

  async submitRename(callback: (data: number) => void): Promise<submitRenameResult> {
    // Keep names latest
    if (!this.isNamesReady) {
      return { status: submitRenameStatus.WAITING_FOR_NAMES };
    } else {
      await this.requestRefresh();
    }

    // Check
    const h = hasDuplicateResultName(this.files);
    if (h) {
      this.duplicatedNames = h;
      meow(`hasDuplicateResultName(this.files) = ${h}`, 'submitRename][meowHonk', meowLevel.INFO);
      return { status: submitRenameStatus.DUPLICATED_NAME, duplicatedNames: h };
    } else {
      this.duplicatedNames = [];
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
        f.operationStatus = meowFileStatus.PROCESSING;
        await fileIo.rename(f.path, tempNewFilePath);
        f.path = tempNewFilePath;
        // f.originalFullName = f.resultName;
      } catch (e) {
        meow(`fileIo.renameSync("${f.path}", "${tempNewFilePath}") Failed: ${e}`, 'submitRename][pre', meowLevel.ERROR);
        if ((e as BusinessError).code == 13900001) {
          f.operationStatus = meowFileStatus.UNAUTHORIZED;
        } else {
          f.operationStatus = meowFileStatus.ERROR;
        }
      }
      if (index % 20 == 0) {
        callback(index / this.files.length / 2);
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
        meow(`fileIo.renameSync("${f.path}", "${newFilePath}") Failed: ${e}`, 'submitRename', meowLevel.ERROR);
        if ((e as BusinessError).code == 13900001) {
          f.operationStatus = meowFileStatus.UNAUTHORIZED;
        } else {
          f.operationStatus = meowFileStatus.ERROR;
        }
      }
      if (index % 20 == 0) {
        callback((1 + index / this.files.length) / 2);
      }
    }

    callback(1);

    this.requestRefresh();
    return { status: submitRenameStatus.SUCCEED };
  }

  addFiles(newPaths: string[]) {
    // Create a Set of existing paths for fast duplicate checking
    const existingPaths = new Set(this.files.map(file => file.path));
    const filesToAdd: meowFile[] = [];
    const pureFilesToAdd: meowFile[] = [];

    for (const filePath of newPaths) {
      if (!existingPaths.has(filePath)) {
        let f = new meowFile(filePath)
        filesToAdd.push(f);
        pureFilesToAdd.push(purifyObject(f) as meowFile);
        existingPaths.add(filePath); // prevent duplicates within newPaths
      }
    }

    if (filesToAdd.length > 0) {
      this.files.push(...filesToAdd);
      this.pureFiles.push(...pureFilesToAdd);
      this.requestRefresh(); // only refresh when changes occur
    }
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
 * Build a file name.
 * @param f The file item.
 * @param fileIdx The index of this file in the entire list.
 * @param blocks The rule blocks.
 * @returns A string, the formatted result file name.
 * */
export function buildOneFileName(f: meowFile, fileIdx: number, blocks: meowNameBlock[]) {
  let newFileNameBlocks: string[] = [];
  for (let woof = 0; woof < blocks.length; woof++) {
    const b = blocks[woof];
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
      const fSize = f.size;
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
          // meow(`const formatted = "${thisPart}".replace(new RegExp("${exp}", "${sign}"), "${b.regexReplacePattern}"); Result is ${formatted}`, 'buildOneFileName', meowLevel.INFO);
        }
        // meow(`const matchResult = "${f.originalFullName}".match(new RegExp("${exp}", "${sign}")); Result is ${matchResult}`, 'buildOneFileName', meowLevel.INFO);
      } catch (e) {
        meow(`const matchResult = "${f.originalFullName}".match(new RegExp("${exp}", "${sign}")); Failed: ${e}`, 'buildOneFileName', meowLevel.WARN);
      }
    } else if (b.type == meowBlockType.MTIME) {
      const d = new Date(f.mtime);
      thisPart = timeFormatter(d, b.dateTimeCustomFormat, b.textContent, b.dateFixedLength);
    } else if (b.type == meowBlockType.CTIME) {
      const d = new Date(f.ctime);
      thisPart = timeFormatter(d, b.dateTimeCustomFormat, b.textContent, b.dateFixedLength);
    } else if (b.type == meowBlockType.MDATE) {
      const d = new Date(f.mtime);
      thisPart = dateFormatter(d, b.dateTimeCustomFormat, b.textContent, b.dateFixedLength);
    } else if (b.type == meowBlockType.CDATE) {
      const d = new Date(f.ctime);
      thisPart = dateFormatter(d, b.dateTimeCustomFormat, b.textContent, b.dateFixedLength);
    }
    // Text case
    thisPart = meowHonk.addCase(thisPart, b.caseMode);
    newFileNameBlocks.push(thisPart!);
  }
  return newFileNameBlocks.join('');
}

/**
 * 检测 meowFile 数组中是否有重复的 resultName
 * @param arr - meowFile 对象数组
 * @returns 存在重复的 resultName 返回 那个 name 的下标[]，否则返回 undefined
 * @author DeepSeek Web @ Feb 27 2026
 */
function hasDuplicateResultName(arr: meowFile[]) {
  const indexMap = new Map<string, number[]>();
  for (let i = 0; i < arr.length; i++) {
    const name = arr[i].resultName;
    if (!indexMap.has(name)) {
      indexMap.set(name, []);
    }
    indexMap.get(name)!.push(i);
  }

  const duplicateGroups: number[][] = [];
  for (const indices of indexMap.values()) {
    if (indices.length > 1) {
      duplicateGroups.push(indices);
    }
  }

  return duplicateGroups.length > 0 ? duplicateGroups : undefined;
}

// 示例输入: [{resultName:'a'},{resultName:'b'},{resultName:'a'},{resultName:'b'}]
// 返回: [[0,2], [1,3]]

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
 * @author DeepSeek Web @ Feb 25 2026
 */
function dateFormatter(d: Date, dateCustomFormat: boolean, textContent: string, dateFixedLength: boolean) {
  let year = d.getFullYear().toString();
  let month = (d.getMonth() + 1).toString();
  let day = d.getDate().toString();

  if (dateFixedLength) {
    month = month.length === 1 ? '0' + month : month;
    day = day.length === 1 ? '0' + day : day;
  }

  if (!dateCustomFormat) {
    return `${year}-${month}-${day}`; // 最快路径
  }

  return textContent.replace(/\$(y|m|d)/g, (_, key: string) => {
    if (key === 'y') {
      return year;
    }
    if (key === 'm') {
      return month;
    }
    return day;
  });
}

function timeFormatter(d: Date, timeCustomFormat: boolean, textContent: string, timeFixedLength: boolean) {
  let hours = d.getHours().toString();
  let minutes = d.getMinutes().toString();
  let seconds = d.getSeconds().toString();

  if (timeFixedLength) {
    // 手动补零，比 padStart 更高效
    hours = hours.length === 1 ? '0' + hours : hours;
    minutes = minutes.length === 1 ? '0' + minutes : minutes;
    seconds = seconds.length === 1 ? '0' + seconds : seconds;
  }

  // 快速路径：默认格式 '$h:$m:$s'，直接字符串拼接
  if (!timeCustomFormat) {
    return `${hours}:${minutes}:${seconds}`;
  }

  // 一次正则替换，避免多次 replaceAll 扫描字符串
  return textContent.replace(/\$(h|m|s)/g, (_, key: string) => {
    if (key === 'h') {
      return hours;
    }
    if (key === 'm') {
      return minutes;
    }
    return seconds; // key === 's'
  });
}