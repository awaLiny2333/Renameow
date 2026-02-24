import { meow, meowLevel } from '../catstypicalframework/utils/catsLogger';
import { meowFile } from './meowFile';
import { buildOneFileName } from './meowHonk';
import { meowNameBlock } from './meowNameBlock';
import { taskpool } from '@kit.ArkTS';

@Concurrent
function realRefreshExt(files: meowFile[], blocks: meowNameBlock[]) {
  let resultNames: string[] = [];
  for (let index = 0; index < files.length; index++) {
    let resultName = '';
    try {
      resultName = buildOneFileName(files[index], index, blocks);
    } catch (e) {
      meow(`resultName = this.buildOneFileName(${index}); Failed: ${e}`, 'meowHonk][refresh', meowLevel.ERROR);
    }
    resultNames.push(resultName);
  }
  return resultNames;
}

export async function realRefreshAsync(files: meowFile[], blocks: meowNameBlock[]) {
  let task: taskpool.Task = new taskpool.Task(realRefreshExt, files, blocks);
  try {
    return await taskpool.execute(task) as string[];
  } catch (e) {
    meow(`return await taskpool.execute(task) as string[]; Failed: ${e}`, 'realRefreshAsync', meowLevel.ERROR);
  }
  return undefined;
}