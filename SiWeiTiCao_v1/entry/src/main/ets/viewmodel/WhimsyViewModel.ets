import { Context } from '@kit.AbilityKit';
import { WhimsyItem } from '../model/WhimsyItem';
import { WhimsyRepository } from '../repository/WhimsyRepository';

export class WhimsyGroup {
  groupId: number = 0;
  name: string = '';
  subtitle: string = '';
  startId: number = 0;
  endId: number = 0;
  readCount: number = 0;
  totalCount: number = 50;

  constructor(
    groupId: number = 0,
    name: string = '',
    subtitle: string = '',
    startId: number = 0,
    endId: number = 0
  ) {
    this.groupId = groupId;
    this.name = name;
    this.subtitle = subtitle;
    this.startId = startId;
    this.endId = endId;
  }
}

const WHIMSY_GROUP_DEFS: WhimsyGroup[] = [
  new WhimsyGroup(1, '脑洞开胃菜', '热热身，笑一笑', 1, 50),
  new WhimsyGroup(2, '奇思乱炖锅', '越看越上头', 51, 100),
  new WhimsyGroup(3, '怪诞实验室', '不按常理出牌', 101, 150),
  new WhimsyGroup(4, '反转大满贯', '猜到算我输', 151, 200),
  new WhimsyGroup(5, '冷幽默食堂', '冷到发抖，笑到跺脚', 201, 250),
  new WhimsyGroup(6, '压轴奇葩说', '压箱底的灵魂拷问', 251, 300)
];

export class WhimsyMainPageModel {
  groups: WhimsyGroup[] = [];
  loading: boolean = true;
  errorMessage: string = '';
}

export class WhimsyDetailPageModel {
  groupName: string = '';
  items: WhimsyItem[] = [];
  readIds: number[] = [];
  loading: boolean = true;
  errorMessage: string = '';
}

export class WhimsyViewModel {
  private readonly repository: WhimsyRepository = new WhimsyRepository();

  async loadMainPage(context: Context): Promise<WhimsyMainPageModel> {
    const model: WhimsyMainPageModel = new WhimsyMainPageModel();

    try {
      const allItems: WhimsyItem[] = await this.repository.getWhimsyItems(context);
      if (allItems.length === 0) {
        model.errorMessage = '内容加载异常，请检查本地资源';
        model.loading = false;
        return model;
      }

      const groups: WhimsyGroup[] = [];
      for (const def of WHIMSY_GROUP_DEFS) {
        const group: WhimsyGroup = new WhimsyGroup(def.groupId, def.name, def.subtitle, def.startId, def.endId);
        const actualCount: number = allItems.filter((item: WhimsyItem) => item.id >= def.startId && item.id <= def.endId).length;
        group.totalCount = actualCount;
        group.readCount = await this.repository.getGroupReadCount(context, def.groupId);
        groups.push(group);
      }

      model.groups = groups;
      model.loading = false;
    } catch (error) {
      model.errorMessage = `数据加载失败：${(error as Error).message ?? '未知错误'}`;
      model.loading = false;
    }

    return model;
  }

  async loadDetailPage(context: Context, groupId: number): Promise<WhimsyDetailPageModel> {
    const model: WhimsyDetailPageModel = new WhimsyDetailPageModel();

    try {
      const allItems: WhimsyItem[] = await this.repository.getWhimsyItems(context);
      const groupDef: WhimsyGroup | undefined = WHIMSY_GROUP_DEFS.find((g: WhimsyGroup) => g.groupId === groupId);

      if (!groupDef) {
        model.errorMessage = '无效的分组';
        model.loading = false;
        return model;
      }

      model.groupName = groupDef.name;
      model.items = allItems.filter((item: WhimsyItem) => item.id >= groupDef.startId && item.id <= groupDef.endId);
      model.readIds = await this.repository.getReadIds(context);
      model.loading = false;
    } catch (error) {
      model.errorMessage = `数据加载失败：${(error as Error).message ?? '未知错误'}`;
      model.loading = false;
    }

    return model;
  }

  async markItemRead(context: Context, id: number): Promise<void> {
    await this.repository.markRead(context, id);
  }
}
