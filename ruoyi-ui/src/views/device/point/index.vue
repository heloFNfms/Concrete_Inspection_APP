<template>
  <div class="app-container">
    <el-card class="box-card mb20">
      <template #header>
        <div class="card-header">
          <span class="fw-bold">基桩信息</span>
        </div>
      </template>
      <div>
        <el-descriptions :column="4">
          <!-- <el-descriptions-item label="基桩名称">{{ pileInfo.pileName }}</el-descriptions-item> -->
          <el-descriptions-item label="基桩ID">{{ pileInfo.pileId }}</el-descriptions-item>
        </el-descriptions>
      </div>
    </el-card>

    <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch" label-width="68px">
      <el-form-item label="点位编号" prop="pointId">
        <el-input v-model="queryParams.pointId" placeholder="请输入点位编号" clearable style="width: 240px" @keyup.enter="handleQuery" />
      </el-form-item>
      <!-- <el-form-item label="点位名称" prop="pointName">
        <el-input v-model="queryParams.pointName" placeholder="请输入点位名称" clearable style="width: 240px" @keyup.enter="handleQuery" />
      </el-form-item> -->
      <el-form-item label="状态" prop="status">
        <el-select v-model="queryParams.status" placeholder="点位状态" clearable style="width: 240px">
          <el-option v-for="dict in statusOptions" :key="dict.value" :label="dict.label" :value="dict.value" />
        </el-select>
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

    <el-table v-loading="loading" :data="pointList" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="55" align="center" />
      <el-table-column label="点位ID" align="center" key="pointId" prop="pointId" v-if="columns[0].visible" />
      <el-table-column label="点位编号" align="center" key="pointId" prop="pointId" v-if="columns[1].visible" :show-overflow-tooltip="true" />
      <!-- <el-table-column label="点位名称" align="center" key="pointName" prop="pointName" v-if="columns[2].visible" :show-overflow-tooltip="true" /> -->
      <el-table-column label="插入顺序" align="center" key="orderNum" prop="orderNum" v-if="columns[3].visible" />
      <el-table-column label="混凝土温度(℃)" align="center" key="concreteTemp" prop="concreteTemp" v-if="columns[4].visible" />
      <el-table-column label="传感器电量(%)" align="center" key="batteryLevel" prop="batteryLevel" v-if="columns[5].visible" />
      <el-table-column label="状态" align="center" key="status" v-if="columns[6].visible">
        <template #default="scope">
          <dict-tag :options="statusOptions" :value="scope.row.status" />
        </template>
      </el-table-column>
      <el-table-column label="创建时间" align="center" prop="createTime" v-if="columns[7].visible" width="160">
        <template #default="scope">
          <span>{{ parseTime(scope.row.createTime) }}</span>
        </template>
      </el-table-column>
      <el-table-column label="操作" align="center" width="220" class-name="small-padding fixed-width">
        <template #default="scope">
          <el-tooltip content="修改" placement="top">
            <el-button link type="primary" icon="Edit" @click="handleUpdate(scope.row)"></el-button>
          </el-tooltip>
          <el-tooltip content="删除" placement="top">
            <el-button link type="primary" icon="Delete" @click="handleDelete(scope.row)"></el-button>
          </el-tooltip>
          <el-tooltip content="历史数据" placement="top">
            <el-button link type="primary" icon="DataLine" @click="handleHistory(scope.row)"></el-button>
          </el-tooltip>
        </template>
      </el-table-column>
    </el-table>
    
    <pagination v-show="total > 0" :total="total" v-model:page="queryParams.pageNum" v-model:limit="queryParams.pageSize" @pagination="getList" />

    <!-- 添加或修改点位对话框 -->
    <el-dialog :title="title" v-model="open" width="550px" append-to-body>
      <el-form :model="form" :rules="rules" ref="pointRef" label-width="120px">
        <el-form-item label="所属基桩" prop="pileId">
          <el-input v-model="pileInfo.pileName" disabled />
          <el-input v-model="form.pileId" type="hidden" />
        </el-form-item>
        <el-form-item label="点位编号" prop="pointId">
          <el-input v-model="form.pointId" placeholder="请输入点位编号" maxlength="30" />
        </el-form-item>
        <!-- <el-form-item label="点位名称" prop="pointName">
          <el-input v-model="form.pointName" placeholder="请输入点位名称" maxlength="30" />
        </el-form-item> -->
        <el-form-item label="插入顺序" prop="orderNum">
          <el-input-number v-model="form.orderNum" :min="1" :max="6" style="width: 100%" />
        </el-form-item>
        <el-form-item label="混凝土温度(℃)" prop="concreteTemp">
          <el-input-number v-model="form.concreteTemp" :precision="2" :step="0.1" :min="0" style="width: 100%" />
        </el-form-item>
        <el-form-item label="传感器电量(%)" prop="batteryLevel">
          <el-input-number v-model="form.batteryLevel" :precision="2" :step="0.1" :min="0" :max="100" style="width: 100%" />
        </el-form-item>
        <el-form-item label="状态" prop="status">
          <el-radio-group v-model="form.status">
            <el-radio v-for="dict in statusOptions" :key="dict.value" :label="dict.value">{{dict.label}}</el-radio>
          </el-radio-group>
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

    <!-- 历史数据对话框 -->
    <el-dialog :title="'历史数据'" v-model="historyOpen" width="70%" append-to-body>
      <div class="mb20">
        <el-descriptions :column="3" border>
          <el-descriptions-item label="基桩ID">{{ pileInfo?.pileId }}</el-descriptions-item>
          <el-descriptions-item label="插入顺序">{{ historyPoint?.orderNum }}</el-descriptions-item>
          <el-descriptions-item label="点位ID">{{ historyPoint?.pointId }}</el-descriptions-item>
        </el-descriptions>
      </div>
      <el-table v-loading="historyLoading" :data="historyData" style="width: 100%">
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
        v-show="historyTotal>0"
        :total="historyTotal"
        v-model:page="historyQuery.pageNum"
        v-model:limit="historyQuery.pageSize"
        @pagination="getHistoryData"
      />
      <template #footer>
        <div class="dialog-footer">
          <el-button @click="historyOpen = false">关闭</el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup name="PilePoint">
import { listPilePoint, getPilePoint, delPilePoint, addPilePoint, updatePilePoint, listLatestPilePointByPileId } from "@/api/device/pilePoint";
import { listSensorData, listSensorDataByPileIdAndOrderNum } from "@/api/device/sensorData";

const router = useRouter();
const route = useRoute();
const { proxy } = getCurrentInstance();
const props = defineProps({
  pileId: {
    type: [Number, String],
    default: undefined
  },
  pileName: {
    type: String,
    default: '未知基桩'
  }
});

const pointList = ref([]);
const open = ref(false);
const loading = ref(true);
const showSearch = ref(true);
const ids = ref([]);
const single = ref(true);
const multiple = ref(true);
const total = ref(0);
const title = ref("");
const dateRange = ref([]);

// 历史数据相关
const historyOpen = ref(false);
const historyLoading = ref(false);
const historyData = ref([]);
const historyTotal = ref(0);
const historyPoint = ref({});
const historyDateRange = ref([]);
const historyQuery = ref({
  pageNum: 1,
  pageSize: 10,
  pointId: undefined
});

// 基桩信息
const pileInfo = ref({
  pileId: props.pileId || route.query.pileId,
  pileName: props.pileName || route.query.pileName || '未知基桩'
});

// 状态数据字典
const statusOptions = ref([
  { value: "0", label: "正常" },
  { value: "1", label: "异常" }
]);

// 列显隐信息
const columns = ref([
  { key: 0, label: `点位ID`, visible: false },
  { key: 1, label: `点位编号`, visible: true },
  { key: 2, label: `点位名称`, visible: true },
  { key: 3, label: `插入顺序`, visible: true },
  { key: 4, label: `混凝土温度(℃)`, visible: true },
  { key: 5, label: `传感器电量(%)`, visible: true },
  { key: 6, label: `状态`, visible: true },
  { key: 7, label: `创建时间`, visible: true }
]);

const data = reactive({
  form: {},
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    pileId: undefined,
    pointId: undefined,
    pointName: undefined,
    status: undefined
  },
  rules: {
    pileId: [
      { required: true, message: "所属基桩不能为空", trigger: "blur" }
    ],
    pointId: [
      { required: true, message: "点位编号不能为空", trigger: "blur" },
      { min: 2, max: 30, message: "点位编号长度必须介于 2 和 30 之间", trigger: "blur" }
    ],
    pointName: [
      { required: true, message: "点位名称不能为空", trigger: "blur" },
      { min: 2, max: 30, message: "点位名称长度必须介于 2 和 30 之间", trigger: "blur" }
    ],
    orderNum: [
      { required: true, message: "插入顺序不能为空", trigger: "blur" }
    ],
    concreteTemp: [
      { required: true, message: "混凝土温度不能为空", trigger: "blur" }
    ],
    batteryLevel: [
      { required: true, message: "传感器电量不能为空", trigger: "blur" }
    ],
    status: [
      { required: true, message: "状态不能为空", trigger: "change" }
    ]
  }
});

const { queryParams, form, rules } = toRefs(data);

/** 初始化 */
function init() {
  // 优先使用props参数，其次使用路由参数
  pileInfo.value.pileId = props.pileId || route.query.pileId || pileInfo.value.pileId;
  pileInfo.value.pileName = props.pileName || route.query.pileName || pileInfo.value.pileName || '未知基桩';
  
  if (pileInfo.value.pileId) {
    queryParams.value.pileId = pileInfo.value.pileId;
  }
}

/** 查询点位列表 */
function getList() {
  loading.value = true;
  listPilePoint(proxy.addDateRange(queryParams.value, dateRange.value)).then(response => {
    pointList.value = response.rows;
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
    pointId: undefined,
    pileId: pileInfo.value.pileId,
    pointId: undefined,
    pointName: undefined,
    orderNum: undefined,
    concreteTemp: undefined,
    batteryLevel: 100,
    status: "0",
    remark: undefined
  };
  proxy.resetForm("pointRef");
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
  queryParams.value.pileId = pileInfo.value.pileId; // 保留基桩ID查询条件
  handleQuery();
}

/** 多选框选中数据 */
function handleSelectionChange(selection) {
  ids.value = selection.map(item => item.pointId);
  single.value = selection.length != 1;
  multiple.value = !selection.length;
}

/** 新增按钮操作 */
function handleAdd() {
  reset();
  open.value = true;
  title.value = "添加点位";
}

/** 修改按钮操作 */
function handleUpdate(row) {
  reset();
  const pointId = row.pointId || ids.value[0];
  getPilePoint(pointId).then(response => {
    form.value = response.data;
    open.value = true;
    title.value = "修改点位";
  });
}

/** 提交按钮 */
function submitForm() {
  proxy.$refs["pointRef"].validate(valid => {
    if (valid) {
      if (form.value.pointId != undefined) {
        updatePilePoint(form.value).then(response => {
          proxy.$modal.msgSuccess("修改成功");
          open.value = false;
          getList();
        });
      } else {
        addPilePoint(form.value).then(response => {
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
  const pointIds = row.pointId || ids.value;
  proxy.$modal.confirm('是否确认删除点位编号为"' + pointIds + '"的数据项？').then(function() {
    return delPilePoint(pointIds);
  }).then(() => {
    getList();
    proxy.$modal.msgSuccess("删除成功");
  }).catch(() => {});
}

/** 导出按钮操作 */
function handleExport() {
  proxy.download("device/point/export", {
    ...queryParams.value
  }, `point_${new Date().getTime()}.xlsx`);
}

/** 查看历史数据 */
function handleHistory(row) {
  historyPoint.value = row;
  historyQuery.value.pointId = row.pointId;
  historyDateRange.value = [];
  historyQuery.value.pageNum = 1;
  historyOpen.value = true;
  getHistoryData();
}

/** 查询历史数据 */
function getHistoryData() {
  historyLoading.value = true;
  // 使用基桩ID和orderNum查询历史数据
  listSensorDataByPileIdAndOrderNum(pileInfo.value.pileId, historyPoint.value.orderNum).then(response => {
    historyData.value = response.rows || [];
    historyTotal.value = response.total || 0;
    historyLoading.value = false;
  }).catch(error => {
    console.error("获取历史数据失败", error);
    proxy.$modal.msgError("获取历史数据失败，请联系管理员");
    historyLoading.value = false;
    historyData.value = [];
    historyTotal.value = 0;
  });
}

/** 重置历史数据查询 */
function resetHistoryQuery() {
  historyDateRange.value = [];
  historyQuery.value.pageNum = 1;
  getHistoryData();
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