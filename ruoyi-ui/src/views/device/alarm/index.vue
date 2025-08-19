<template>
  <div class="app-container">
    <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch" label-width="80px">
      <el-form-item label="报警类型" prop="alarmType">
        <el-select v-model="queryParams.alarmType" placeholder="报警类型" clearable style="width: 240px">
          <el-option value="0" label="设备报警" />
          <el-option value="1" label="基桩报警" />
        </el-select>
      </el-form-item>
      <el-form-item label="报警级别" prop="alarmLevel">
        <el-select v-model="queryParams.alarmLevel" placeholder="报警级别" clearable style="width: 240px">
          <el-option value="0" label="一般" />
          <el-option value="1" label="严重" />
          <el-option value="2" label="紧急" />
        </el-select>
      </el-form-item>
      <el-form-item label="报警内容" prop="alarmContent">
        <el-input v-model="queryParams.alarmContent" placeholder="请输入报警内容" clearable style="width: 240px" @keyup.enter="handleQuery" />
      </el-form-item>
      <el-form-item label="设备名称" prop="deviceName">
        <el-input v-model="queryParams.deviceName" placeholder="请输入设备名称" clearable style="width: 240px" @keyup.enter="handleQuery" />
      </el-form-item>
      <el-form-item label="报警状态" prop="status">
        <el-select v-model="queryParams.status" placeholder="报警状态" clearable style="width: 240px">
          <el-option value="0" label="未确认" />
          <el-option value="1" label="已确认" />
        </el-select>
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="Search" @click="handleQuery">搜索</el-button>
        <el-button icon="Refresh" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button type="primary" plain icon="Check" :disabled="multiple" @click="handleConfirm" v-hasPermi="['device:alarm:confirm']">确认报警</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="danger" plain icon="Delete" :disabled="multiple" @click="handleDelete" v-hasPermi="['device:alarm:remove']">批量删除</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="warning" plain icon="Download" @click="handleExport" v-hasPermi="['device:alarm:export']">导出</el-button>
      </el-col>
      <right-toolbar v-model:showSearch="showSearch" @queryTable="getList" :columns="columns"></right-toolbar>
    </el-row>

    <el-table v-loading="loading" :data="alarmList" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="55" align="center" />
      <el-table-column label="报警ID" align="center" key="alarmId" prop="alarmId" v-if="columns[0].visible" />
      <el-table-column label="报警类型" align="center" key="alarmType" v-if="columns[1].visible">
        <template #default="scope">
          <el-tag :type="scope.row.alarmType === '0' ? 'primary' : 'warning'">
            {{ scope.row.alarmType === '0' ? '设备报警' : '基桩报警' }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="报警级别" align="center" key="alarmLevel" v-if="columns[2].visible">
        <template #default="scope">
          <el-tag :type="scope.row.alarmLevel === '0' ? 'info' : (scope.row.alarmLevel === '1' ? 'warning' : 'danger')">
            {{ scope.row.alarmLevel === '0' ? '一般' : (scope.row.alarmLevel === '1' ? '严重' : '紧急') }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="报警内容" align="center" key="alarmContent" prop="alarmContent" v-if="columns[3].visible" :show-overflow-tooltip="true" />
      <el-table-column label="来源名称" align="center" key="sourceName" v-if="columns[4].visible">
        <template #default="scope">
          <el-button type="text" @click="handleToSource(scope.row)">{{ scope.row.sourceName }}</el-button>
        </template>
      </el-table-column>
      <el-table-column label="设备名称" align="center" key="deviceName" v-if="columns[5].visible">
        <template #default="scope">
          <el-button type="text" @click="handleToDevice(scope.row)">{{ scope.row.deviceName }}</el-button>
        </template>
      </el-table-column>
      <el-table-column label="报警时间" align="center" prop="alarmTime" v-if="columns[6].visible" width="160">
        <template #default="scope">
          <span>{{ parseTime(scope.row.alarmTime) }}</span>
        </template>
      </el-table-column>
      <el-table-column label="状态" align="center" key="status" v-if="columns[7].visible">
        <template #default="scope">
          <el-tag :type="scope.row.status === '0' ? 'danger' : 'success'">
            {{ scope.row.status === '0' ? '未确认' : '已确认' }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="确认时间" align="center" prop="confirmTime" v-if="columns[8].visible" width="160">
        <template #default="scope">
          <span>{{ parseTime(scope.row.confirmTime) }}</span>
        </template>
      </el-table-column>
      <el-table-column label="确认人" align="center" key="confirmBy" prop="confirmBy" v-if="columns[9].visible" />
      <el-table-column label="操作" align="center" width="150" class-name="small-padding fixed-width">
        <template #default="scope">
          <el-tooltip content="确认" placement="top" v-if="scope.row.status === '0'">
            <el-button link type="primary" icon="Check" @click="handleConfirm(scope.row)" v-hasPermi="['device:alarm:confirm']"></el-button>
          </el-tooltip>
          <el-tooltip content="查看详情" placement="top">
            <el-button link type="primary" icon="View" @click="handleView(scope.row)"></el-button>
          </el-tooltip>
          <el-tooltip content="删除" placement="top">
            <el-button link type="primary" icon="Delete" @click="handleDelete(scope.row)" v-hasPermi="['device:alarm:remove']"></el-button>
          </el-tooltip>
        </template>
      </el-table-column>
    </el-table>
    
    <pagination v-show="total > 0" :total="total" v-model:page="queryParams.pageNum" v-model:limit="queryParams.pageSize" @pagination="getList" />

    <!-- 查看报警详情对话框 -->
    <el-dialog :title="title" v-model="open" width="600px" append-to-body>
      <el-descriptions :column="2" border>
        <el-descriptions-item label="报警ID">{{ form.alarmId }}</el-descriptions-item>
        <el-descriptions-item label="报警类型">
          {{ form.alarmType === '0' ? '设备报警' : '基桩报警' }}
        </el-descriptions-item>
        <el-descriptions-item label="报警级别">
          {{ form.alarmLevel === '0' ? '一般' : (form.alarmLevel === '1' ? '严重' : '紧急') }}
        </el-descriptions-item>
        <el-descriptions-item label="报警内容">{{ form.alarmContent }}</el-descriptions-item>
        <el-descriptions-item label="报警来源">{{ form.sourceName }}</el-descriptions-item>
        <el-descriptions-item label="设备名称">{{ form.deviceName }}</el-descriptions-item>
        <el-descriptions-item label="报警时间">{{ parseTime(form.alarmTime) }}</el-descriptions-item>
        <el-descriptions-item label="状态">
          {{ form.status === '0' ? '未确认' : '已确认' }}
        </el-descriptions-item>
        <el-descriptions-item label="确认时间" v-if="form.confirmTime">{{ parseTime(form.confirmTime) }}</el-descriptions-item>
        <el-descriptions-item label="确认人" v-if="form.confirmBy">{{ form.confirmBy }}</el-descriptions-item>
        <el-descriptions-item label="备注" :span="2">{{ form.remark }}</el-descriptions-item>
      </el-descriptions>
      <template #footer>
        <div class="dialog-footer">
          <el-button @click="open = false">关 闭</el-button>
          <el-button type="primary" v-if="form.status === '0'" @click="confirmSingleAlarm">确 认</el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup name="Alarm">
import { listAlarm, getAlarm, delAlarm, confirmAlarm } from "@/api/device/alarm";

const router = useRouter();
const { proxy } = getCurrentInstance();

const alarmList = ref([]);
const open = ref(false);
const loading = ref(true);
const showSearch = ref(true);
const ids = ref([]);
const single = ref(true);
const multiple = ref(true);
const total = ref(0);
const title = ref("");

// 列显隐信息
const columns = ref([
  { key: 0, label: `报警ID`, visible: false },
  { key: 1, label: `报警类型`, visible: true },
  { key: 2, label: `报警级别`, visible: true },
  { key: 3, label: `报警内容`, visible: true },
  { key: 4, label: `来源名称`, visible: true },
  { key: 5, label: `设备名称`, visible: true },
  { key: 6, label: `报警时间`, visible: true },
  { key: 7, label: `状态`, visible: true },
  { key: 8, label: `确认时间`, visible: true },
  { key: 9, label: `确认人`, visible: true }
]);

const data = reactive({
  form: {},
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    alarmType: undefined,
    alarmLevel: undefined,
    alarmContent: undefined,
    deviceName: undefined,
    status: undefined
  }
});

const { queryParams, form } = toRefs(data);

/** 查询报警记录列表 */
function getList() {
  loading.value = true;
  listAlarm(queryParams.value).then(response => {
    alarmList.value = response.rows;
    total.value = response.total;
    loading.value = false;
  });
}

/** 取消按钮 */
function cancel() {
  open.value = false;
  reset();
}

/** 表单重置 */
function reset() {
  form.value = {
    alarmId: undefined,
    alarmType: undefined,
    alarmLevel: undefined,
    alarmContent: undefined,
    sourceId: undefined,
    sourceType: undefined,
    deviceId: undefined,
    alarmTime: undefined,
    status: undefined,
    confirmTime: undefined,
    confirmBy: undefined,
    remark: undefined
  };
}

/** 搜索按钮操作 */
function handleQuery() {
  queryParams.value.pageNum = 1;
  getList();
}

/** 重置按钮操作 */
function resetQuery() {
  proxy.resetForm("queryRef");
  handleQuery();
}

/** 多选框选中数据 */
function handleSelectionChange(selection) {
  ids.value = selection.map(item => item.alarmId);
  single.value = selection.length != 1;
  multiple.value = !selection.length;
}

/** 查看按钮操作 */
function handleView(row) {
  reset();
  const alarmId = row.alarmId || ids.value[0];
  getAlarm(alarmId).then(response => {
    form.value = response.data;
    open.value = true;
    title.value = "查看报警详情";
  });
}

/** 确认单个报警 */
function confirmSingleAlarm() {
  confirmAlarm(form.value.alarmId).then(response => {
    proxy.$modal.msgSuccess("确认成功");
    open.value = false;
    getList();
  });
}

/** 批量确认按钮操作 */
function handleConfirm(row) {
  const alarmIds = row.alarmId || ids.value;
  proxy.$modal.confirm('是否确认选中的报警记录？').then(function() {
    if (Array.isArray(alarmIds)) {
      // 批量确认
      let promises = [];
      alarmIds.forEach(id => {
        promises.push(confirmAlarm(id));
      });
      Promise.all(promises).then(() => {
        proxy.$modal.msgSuccess("确认成功");
        getList();
      }).catch(() => {});
    } else {
      // 单个确认
      confirmAlarm(alarmIds).then(() => {
        proxy.$modal.msgSuccess("确认成功");
        getList();
      }).catch(() => {});
    }
  }).catch(() => {});
}

/** 删除按钮操作 */
function handleDelete(row) {
  const alarmIds = row.alarmId || ids.value;
  proxy.$modal.confirm('是否确认删除报警记录？').then(function() {
    return delAlarm(alarmIds);
  }).then(() => {
    getList();
    proxy.$modal.msgSuccess("删除成功");
  }).catch(() => {});
}

/** 导出按钮操作 */
function handleExport() {
  proxy.download("device/alarm/export", {
    ...queryParams.value
  }, `alarm_${new Date().getTime()}.xlsx`);
}

/** 跳转到设备详情页面 */
function handleToDevice(row) {
  // 先跳转到设备列表页面
  router.push({ path: '/device/device' });
  // 通知用户可以在设备列表查看此设备
  proxy.$modal.msgInfo(`请在设备列表中查找ID为 ${row.deviceId} 的设备`);
}

/** 跳转到来源详情页面 */
function handleToSource(row) {
  if (row.sourceType === '0') {
    // 设备报警，跳转到设备页面
    router.push({ path: '/device/device' });
    proxy.$modal.msgInfo(`请在设备列表中查找ID为 ${row.deviceId} 的设备`);
  } else if (row.sourceType === '1') {
    // 基桩报警，跳转到基桩管理页面
    router.push({
      path: '/device/pile',
      query: {
        deviceId: row.deviceId,
        deviceName: row.deviceName
      }
    });
    // 通知用户可以在基桩列表查看此基桩
    proxy.$modal.msgInfo(`请在基桩列表中查找ID为 ${row.sourceId} 的基桩`);
  }
}

getList();
</script> 