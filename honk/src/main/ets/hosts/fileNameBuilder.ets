import { meow, meowLevel } from '../catstypicalframework/utils/catsLogger';
import { meowFile } from './meowFile';
import { buildOneFileName } from './meowHonk';
import { meowNameBlock } from './meowNameBlock';
import { taskpool } from '@kit.ArkTS';

@Concurrent
function realRefreshExt(files: meowFile[], blocks: meowNameBlock[], indexOffset: number) {
  let resultNames: string[] = [];
  for (let index = 0; index < files.length; index++) {
    let resultName = '';
    try {
      resultName = buildOneFileName(files[index], index + indexOffset, blocks);
    } catch (e) {
      meow(`resultName = this.buildOneFileName(${index}); Failed: ${e}`, 'meowHonk][refresh', meowLevel.ERROR);
    }
    resultNames.push(resultName);
  }
  return resultNames;
}

export async function realRefreshAsync(files: meowFile[], blocks: meowNameBlock[]) {
  const totalLength = files.length;

  if (totalLength < 200) {
    // One task
    let task: taskpool.Task = new taskpool.Task(realRefreshExt, files, blocks, 0);
    try {
      return [await taskpool.execute(task) as string[]];
    } catch (e) {
      meow(`return await taskpool.execute(task) as string[]; Failed: ${e}`, 'realRefreshAsync', meowLevel.ERROR);
    }
  } else {
    // Task group
    let group: taskpool.TaskGroup = new taskpool.TaskGroup();
    const groupCount = 40;
    const groupSize = Math.floor(totalLength / groupCount);

    try {
      const t0 = Date.now();
      for (let idx = 0; idx < groupCount - 1; idx++) {
        let part = files.slice(idx * groupSize, (idx + 1) * groupSize);
        group.addTask(realRefreshExt, part, blocks, idx * groupSize);
      }
      let part = files.slice((groupCount - 1) * groupSize)
      group.addTask(realRefreshExt, part, blocks, (groupCount - 1) * groupSize);
      let groupResult = await taskpool.execute(group) as string[][];
      meow(`Taskgroup! (${Date.now() - t0} ms)`, 'fileNameBuilder][realRefreshAsync', meowLevel.INFO);
      return groupResult;
    } catch (e) {
      meow(`return await taskpool.execute(group) as string[]; Failed: ${e}`, 'realRefreshAsync', meowLevel.ERROR);
    }
  }

  return undefined;
}

export function purifyObject(obj: object): object {
  return JSON.parse(JSON.stringify(obj).replace(/__ob_/g, ''));
}