<template>
  <div class="app-container">
    <el-card class="box-card mb20">
      <template #header>
        <div class="card-header">
          <span class="fw-bold">设备信息</span>
        </div>
      </template>
      <div>
        <el-descriptions :column="4">
          <el-descriptions-item label="设备名称">{{ deviceInfo.deviceName }}</el-descriptions-item>
          <el-descriptions-item label="设备ID">{{ deviceInfo.deviceId }}</el-descriptions-item>
        </el-descriptions>
      </div>
    </el-card>

    <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch" label-width="68px">
      <el-form-item label="基桩编号" prop="pileId">
        <el-input v-model="queryParams.pileId" placeholder="请输入基桩编号" clearable style="width: 240px" @keyup.enter="handleQuery" />
      </el-form-item>
      <el-form-item label="基桩名称" prop="pileName">
        <el-input v-model="queryParams.pileName" placeholder="请输入基桩名称" clearable style="width: 240px" @keyup.enter="handleQuery" />
      </el-form-item>

      <el-form-item>
        <el-button type="primary" icon="Search" @click="handleQuery">搜索</el-button>
        <el-button icon="Refresh" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button type="primary" plain icon="Plus" @click="handleAdd">新增</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="success" plain icon="Edit" :disabled="single" @click="handleUpdate">修改</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="danger" plain icon="Delete" :disabled="multiple" @click="handleDelete">删除</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="warning" plain icon="Download" @click="handleExport">导出</el-button>
      </el-col>
      <right-toolbar v-model:showSearch="showSearch" @queryTable="getList" :columns="columns"></right-toolbar>
    </el-row>

    <el-table v-loading="loading" :data="pileList" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="55" align="center" />
      <el-table-column label="基桩ID" align="center" prop="pileId" v-if="columns[0].visible" />
      <el-table-column label="基桩名称" align="center" prop="pileName" v-if="columns[1].visible" />
      <el-table-column label="经度" align="center" prop="longitude" v-if="columns[2].visible" />
      <el-table-column label="纬度" align="center" prop="latitude" v-if="columns[2].visible" />
      <el-table-column label="室内温度(℃)" align="center" prop="indoorTemp" v-if="columns[3].visible" />
      <el-table-column label="室内湿度(%)" align="center" prop="indoorHumidity" v-if="columns[4].visible" />
      <el-table-column label="CO浓度(ppm)" align="center" prop="coLevel" v-if="columns[5].visible" />
      <el-table-column label="创建时间" align="center" prop="createTime" width="180" v-if="columns[6].visible">
        <template #default="scope">
          <span>{{ parseTime(scope.row.createTime) }}</span>
        </template>
      </el-table-column>
      <el-table-column label="操作" align="center" class-name="small-padding fixed-width">
        <template #default="scope">
          <el-button link type="primary" icon="Edit" @click="handleUpdate(scope.row)" v-hasPermi="['device:pile:edit']">修改</el-button>
          <el-button link type="primary" icon="Delete" @click="handleDelete(scope.row)" v-hasPermi="['device:pile:remove']">删除</el-button>
          <el-button link type="primary" icon="List" @click="handleViewPoints(scope.row)">查看点位</el-button>
          <el-button link type="primary" icon="DataAnalysis" @click="handleIndoorHistory(scope.row)">环境历史</el-button>
        </template>
      </el-table-column>
    </el-table>
    
    <pagination
      v-show="total>0"
      :total="total"
      v-model:page="queryParams.pageNum"
      v-model:limit="queryParams.pageSize"
      @pagination="getList"
    />

    <!-- 添加或修改基桩对话框 -->
    <el-dialog :title="title" v-model="open" width="550px" append-to-body>
      <el-form :model="form" :rules="rules" ref="pileRef" label-width="100px">
        <el-form-item label="所属设备" prop="deviceId">
          <el-input v-model="deviceInfo.deviceName" disabled />
          <el-input v-model="form.deviceId" type="hidden" />
        </el-form-item>
        <el-form-item label="基桩名称" prop="pileName">
          <el-input v-model="form.pileName" placeholder="请输入基桩名称" />
        </el-form-item>
        <el-form-item label="经度" prop="longitude">
          <el-input v-model="form.longitude" placeholder="请输入经度" />
        </el-form-item>
        <el-form-item label="纬度" prop="latitude">
          <el-input v-model="form.latitude" placeholder="请输入纬度" />
        </el-form-item>
        <el-form-item label="备注" prop="remark">
          <el-input v-model="form.remark" type="textarea" placeholder="请输入内容" maxlength="200" />
        </el-form-item>
      </el-form>
      <template #footer>
        <div class="dialog-footer">
          <el-button type="primary" @click="submitForm">确 定</el-button>
          <el-button @click="cancel">取 消</el-button>
        </div>
      </template>
    </el-dialog>

    <!-- 室内环境历史数据对话框 -->
    <el-dialog :title="'基桩室内环境历史数据'" v-model="indoorHistoryOpen" width="70%" append-to-body>
      <div class="mb20">
        <el-descriptions :column="2" border>
          <el-descriptions-item label="基桩ID">{{ currentPile?.pileId }}</el-descriptions-item>
          <el-descriptions-item label="设备名称">{{ deviceInfo.deviceName }}</el-descriptions-item>
        </el-descriptions>
      </div>
      <el-table v-loading="indoorLoading" :data="indoorHistoryList" style="width: 100%">
        <el-table-column prop="indoorId" label="记录ID" width="80" />
        <el-table-column prop="indoorTemp" label="室内温度(℃)" />
        <el-table-column prop="indoorHumidity" label="室内湿度(%)" />
        <el-table-column prop="coLevel" label="CO浓度(ppm)" />
        <el-table-column label="记录时间" width="160">
          <template #default="scope">
            <span>{{ parseTime(scope.row.recordTime) }}</span>
          </template>
        </el-table-column>
        <el-table-column label="创建时间" width="160">
          <template #default="scope">
            <span>{{ parseTime(scope.row.createTime) }}</span>
          </template>
        </el-table-column>
      </el-table>
      <template #footer>
        <div class="dialog-footer">
          <el-button @click="indoorHistoryOpen = false">关闭</el-button>
        </div>
      </template>
    </el-dialog>

    <!-- 基桩最新点位数据对话框 -->
    <el-dialog :title="'基桩点位最新数据'" v-model="latestPointsOpen" width="70%" append-to-body>
      <div class="mb20">
        <el-descriptions :column="2" border>
          <el-descriptions-item label="基桩ID">{{ currentPile?.pileId }}</el-descriptions-item>
          <el-descriptions-item label="设备名称">{{ deviceInfo.deviceName }}</el-descriptions-item>
        </el-descriptions>
      </div>
      <el-table v-loading="latestPointsLoading" :data="latestPointsList" style="width: 100%">
        <el-table-column prop="pointId" label="点位ID" width="80" />
        <el-table-column prop="orderNum" label="插入顺序" width="80" />
        <el-table-column prop="concreteTemp" label="混凝土温度(℃)" />
        <el-table-column prop="batteryLevel" label="传感器电量(%)" />
        <el-table-column label="状态" width="80">
          <template #default="scope">
            <dict-tag :options="statusOptions" :value="scope.row.status" />
          </template>
        </el-table-column>
        <el-table-column label="创建时间" width="160">
          <template #default="scope">
            <span>{{ parseTime(scope.row.createTime) }}</span>
          </template>
        </el-table-column>
        <el-table-column label="操作" align="center" width="120">
          <template #default="scope">
            <el-button link type="primary" icon="DataLine" @click="handleViewSensorData(scope.row)">历史数据</el-button>
          </template>
        </el-table-column>
      </el-table>
      <template #footer>
        <div class="dialog-footer">
          <el-button @click="latestPointsOpen = false">关闭</el-button>
        </div>
      </template>
    </el-dialog>

    <!-- 传感器历史数据对话框 -->
    <el-dialog :title="'传感器历史数据'" v-model="sensorDataOpen" width="70%" append-to-body>
      <div class="mb20">
        <el-descriptions :column="3" border>
          <el-descriptions-item label="基桩ID">{{ currentPile?.pileId }}</el-descriptions-item>
          <el-descriptions-item label="插入顺序">{{ currentPoint?.orderNum }}</el-descriptions-item>
          <el-descriptions-item label="点位ID">{{ currentPoint?.pointId }}</el-descriptions-item>
        </el-descriptions>
      </div>
      <el-table v-loading="sensorDataLoading" :data="sensorDataList" style="width: 100%">
        <el-table-column prop="pointId" label="点位ID" width="80" />
        <el-table-column prop="concreteTemp" label="混凝土温度(℃)" />
        <el-table-column prop="batteryLevel" label="电量(%)" />
        <el-table-column label="状态">
          <template #default="scope">
            <dict-tag :options="statusOptions" :value="scope.row.status" />
          </template>
        </el-table-column>
        <el-table-column prop="indoorTemp" label="室内温度(℃)" />
        <el-table-column prop="indoorHumidity" label="室内湿度(%)" />
        <el-table-column prop="coLevel" label="CO浓度(ppm)" />
        <el-table-column label="创建时间" width="160">
          <template #default="scope">
            <span>{{ parseTime(scope.row.createTime) }}</span>
          </template>
        </el-table-column>
      </el-table>
      <pagination
        v-show="sensorDataTotal>0"
        :total="sensorDataTotal"
        v-model:page="sensorDataQuery.pageNum"
        v-model:limit="sensorDataQuery.pageSize"
        @pagination="getSensorData"
      />
      <template #footer>
        <div class="dialog-footer">
          <el-button @click="sensorDataOpen = false">关闭</el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup name="Pile">
import { listPile, getPile, delPile, addPile, updatePile, getPileIndoorHistory } from "@/api/device/pile";
import { listLatestPilePointByPileId } from "@/api/device/pilePoint";
import { listSensorDataByPileIdAndOrderNum, listPileIndoorHistory } from "@/api/device/sensorData";

const router = useRouter();
const route = useRoute();
const { proxy } = getCurrentInstance();
const props = defineProps({
  deviceId: {
    type: [Number, String],
    default: undefined
  },
  deviceName: {
    type: String,
    default: '未知设备'
  }
});

const pileList = ref([]);
const open = ref(false);
const loading = ref(true);
const showSearch = ref(true);
const ids = ref([]);
const single = ref(true);
const multiple = ref(true);
const total = ref(0);
const title = ref("");
const dateRange = ref([]);

// 室内环境历史相关
const indoorHistoryOpen = ref(false);
const indoorLoading = ref(false);
const indoorHistoryList = ref([]);
const currentPile = ref(null);

// 点位最新数据相关
const latestPointsOpen = ref(false);
const latestPointsLoading = ref(false);
const latestPointsList = ref([]);

// 传感器历史数据相关
const sensorDataOpen = ref(false);
const sensorDataLoading = ref(false);
const sensorDataList = ref([]);
const sensorDataTotal = ref(0);
const currentPoint = ref(null);
const sensorDataQuery = ref({
  pageNum: 1,
  pageSize: 10,
});

// 状态数据字典
const statusOptions = ref([
  { value: "0", label: "正常" },
  { value: "1", label: "异常" }
]);

// 设备信息
const deviceInfo = ref({
  deviceId: props.deviceId || route.query.deviceId,
  deviceName: props.deviceName || route.query.deviceName || '未知设备'
});

// 列显隐信息
const columns = ref([
  { key: 0, label: `基桩ID`, visible: false },
  { key: 1, label: `基桩名称`, visible: true },
  { key: 2, label: `经度`, visible: true },
  { key: 3, label: `纬度`, visible: true },
  { key: 4, label: `室内温度(℃)`, visible: true },
  { key: 5, label: `室内湿度(%)`, visible: true },
  { key: 6, label: `CO浓度(ppm)`, visible: true },
  { key: 7, label: `创建时间`, visible: true }
]);

const data = reactive({
  form: {},
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    deviceId: undefined,
    pileId: undefined,
    pileName: undefined
  },
  rules: {
    deviceId: [
      { required: true, message: "所属设备不能为空", trigger: "blur" }
    ],
    pileName: [
      { required: true, message: "基桩名称不能为空", trigger: "blur" }
    ],
    longitude: [
      { required: true, message: "经度不能为空", trigger: "blur" }
    ],
    latitude: [
      { required: true, message: "纬度不能为空", trigger: "blur" }
    ]
  }
});

const { queryParams, form, rules } = toRefs(data);

/** 初始化 */
function init() {
  // 优先使用props参数，其次使用路由参数
  deviceInfo.value.deviceId = props.deviceId || route.query.deviceId || deviceInfo.value.deviceId;
  deviceInfo.value.deviceName = props.deviceName || route.query.deviceName || deviceInfo.value.deviceName || '未知设备';
  
  if (deviceInfo.value.deviceId) {
    queryParams.value.deviceId = deviceInfo.value.deviceId;
  }
}

/** 查询基桩列表 */
function getList() {
  loading.value = true;
  listPile(proxy.addDateRange(queryParams.value, dateRange.value)).then(response => {
    pileList.value = response.rows;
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
    pileId: undefined,
    deviceId: deviceInfo.value.deviceId,
    pileName: undefined,
    longitude: undefined,
    latitude: undefined,
    remark: undefined
  };
  proxy.resetForm("pileRef");
}

/** 搜索按钮操作 */
function handleQuery() {
  queryParams.value.pageNum = 1;
  getList();
}

/** 重置按钮操作 */
function resetQuery() {
  dateRange.value = [];
  proxy.resetForm("queryRef");
  queryParams.value.deviceId = deviceInfo.value.deviceId; // 保留设备ID查询条件
  handleQuery();
}

/** 多选框选中数据 */
function handleSelectionChange(selection) {
  ids.value = selection.map(item => item.pileId);
  single.value = selection.length != 1;
  multiple.value = !selection.length;
}

/** 新增按钮操作 */
function handleAdd() {
  reset();
  open.value = true;
  title.value = "添加基桩";
}

/** 修改按钮操作 */
function handleUpdate(row) {
  reset();
  const pileId = row.pileId || ids.value[0];
  getPile(pileId).then(response => {
    form.value = response.data;
    open.value = true;
    title.value = "修改基桩";
  });
}

/** 提交按钮 */
function submitForm() {
  proxy.$refs["pileRef"].validate(valid => {
    if (valid) {
      if (form.value.pileId != undefined) {
        updatePile(form.value).then(response => {
          proxy.$modal.msgSuccess("修改成功");
          open.value = false;
          getList();
        });
      } else {
        addPile(form.value).then(response => {
          proxy.$modal.msgSuccess("新增成功");
          open.value = false;
          getList();
        });
      }
    }
  });
}

/** 删除按钮操作 */
function handleDelete(row) {
  const pileIds = row.pileId || ids.value;
  proxy.$modal.confirm('是否确认删除基桩编号为"' + pileIds + '"的数据项？').then(function() {
    return delPile(pileIds);
  }).then(() => {
    getList();
    proxy.$modal.msgSuccess("删除成功");
  }).catch(() => {});
}

/** 导出按钮操作 */
function handleExport() {
  proxy.download("device/pile/export", {
    ...queryParams.value
  }, `pile_${new Date().getTime()}.xlsx`);;
}

/** 查看点位按钮操作 */
function handleViewPoints(row) {
  currentPile.value = row;
  latestPointsOpen.value = true;
  latestPointsLoading.value = true;
  
  // 获取基桩所有点位的最新数据
  listLatestPilePointByPileId(row.pileId).then(response => {
    latestPointsList.value = response.rows || [];
    latestPointsLoading.value = false;
  }).catch(error => {
    console.error("获取点位数据失败", error);
    proxy.$modal.msgError("获取点位数据失败，请联系管理员");
    latestPointsLoading.value = false;
    latestPointsList.value = [];
  });
}

/** 查看室内环境历史按钮操作 */
function handleIndoorHistory(row) {
  currentPile.value = row;
  indoorHistoryOpen.value = true;
  indoorLoading.value = true;
  getPileIndoorHistory(row.pileId).then(response => {
    indoorHistoryList.value = response.rows;
    indoorLoading.value = false;
  });
}

/** 查看传感器历史数据 */
function handleViewSensorData(point) {
  currentPoint.value = point;
  sensorDataOpen.value = true;
  sensorDataQuery.value.pageNum = 1;
  getSensorData();
}

/** 获取传感器历史数据 */
function getSensorData() {
  sensorDataLoading.value = true;
  listSensorDataByPileIdAndOrderNum(currentPile.value.pileId, currentPoint.value.orderNum).then(response => {
    console.log("传感历史数据",response)
    sensorDataList.value = response.rows || [];
    sensorDataTotal.value = response.total || 0;
    sensorDataLoading.value = false;
  }).catch(error => {
    console.error("获取传感器历史数据失败", error);
    proxy.$modal.msgError("获取传感器历史数据失败，请联系管理员");
    sensorDataLoading.value = false;
    sensorDataList.value = [];
    sensorDataTotal.value = 0;
  });
}

init();
getList();
</script>

<style scoped>
.mb20 {
  margin-bottom: 20px;
}
.fw-bold {
  font-weight: bold;
}
</style>