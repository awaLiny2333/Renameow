import { bareNameCase, meowBlockType, meowNameBlock } from '../../hosts/meowNameBlock';
import { meowFile, meowFileStatus } from '../../hosts/meowFile';
import { fileIo } from '@kit.CoreFileKit';
import { meow, meowLevel } from '../utils/catsLogger';
import { path_2_uri, pickDirectory } from '../utils/storage';

export enum submitRenameResult {
  SUCCEED = 0,
  DUPLICATED_NAME = 1,
}

@ObservedV2
export class meowMisc {
  @Trace debugOutput: string = '';
  // App
  @Trace blocks: meowNameBlock[] = [
    new meowNameBlock(meowBlockType.BARE_NAME),
    new meowNameBlock(meowBlockType.TEXT, '_'),
    new meowNameBlock(meowBlockType.INDEX),
    new meowNameBlock(meowBlockType.TEXT, '.'),
    new meowNameBlock(meowBlockType.EXT)
  ];
  @Trace files: meowFile[] = [];
  authorizedFolderUris: string[] = [];

  private buildOneFileName(fileIdx: number) {
    let newFileNameBlocks: string[] = [];
    for (let woof = 0; woof < this.blocks.length; woof++) {
      const b = this.blocks[woof];
      let thisPart: string;
      if (b.type == meowBlockType.TEXT) {
        thisPart = b.textContent;
      } else if (b.type == meowBlockType.INDEX) {
        if (b.indexStartFromZero) {
          thisPart = fileIdx.toString();
        } else {
          thisPart = (fileIdx + 1).toString();
        }
      } else if (b.type == meowBlockType.EXT) {
        thisPart = this.files[fileIdx].originalExtensionName;
      } else if (b.type == meowBlockType.BARE_NAME) {
        if (b.bareNameCaseMode == bareNameCase.ORIGINAL) {
          thisPart = this.files[fileIdx].originalBareName;
        } else if (b.bareNameCaseMode == bareNameCase.UPPER) {
          thisPart = this.files[fileIdx].originalBareName.toUpperCase();
        } else if (b.bareNameCaseMode == bareNameCase.LOWER) {
          thisPart = this.files[fileIdx].originalBareName.toLowerCase();
        }
      }
      newFileNameBlocks.push(thisPart!);
    }
    return newFileNameBlocks.join('');
  }

  refresh() {
    for (let index = 0; index < this.files.length; index++) {
      this.files[index].resultName = this.buildOneFileName(index);
    }
  }

  async submitRename() {
    // Check
    if (hasDuplicateResultName(this.files)) {
      return submitRenameResult.DUPLICATED_NAME;
    }

    // Authorization
    for (let index = 0; index < this.files.length; index++) {
      const folderUri = path_2_uri(this.files[index].folderPath);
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