<template>
  <div class="app-container">
    <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch" label-width="68px">
      <el-form-item label="设备编号" prop="deviceCode">
        <el-input v-model="queryParams.deviceCode" placeholder="请输入设备编号" clearable style="width: 240px" @keyup.enter="handleQuery" />
      </el-form-item>
      <el-form-item label="设备名称" prop="deviceName">
        <el-input v-model="queryParams.deviceName" placeholder="请输入设备名称" clearable style="width: 240px" @keyup.enter="handleQuery" />
      </el-form-item>

      <el-form-item label="所属分组" prop="groupName">
        <el-input v-model="queryParams.groupName" placeholder="请输入所属分组" clearable style="width: 240px" @keyup.enter="handleQuery" />
      </el-form-item>
      <el-form-item label="设备状态" prop="status">
        <el-select v-model="queryParams.status" placeholder="设备状态" clearable style="width: 240px">
          <el-option value="0" label="正常" />
          <el-option value="1" label="故障" />
          <el-option value="2" label="离线" />
        </el-select>
      </el-form-item>
      <el-form-item label="创建时间" style="width: 308px">
        <el-date-picker v-model="dateRange" value-format="YYYY-MM-DD" type="daterange" range-separator="-" start-placeholder="开始日期" end-placeholder="结束日期"></el-date-picker>
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="Search" @click="handleQuery">搜索</el-button>
        <el-button icon="Refresh" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button type="primary" plain icon="Plus" @click="handleAdd" v-hasPermi="['device:device:add']">新增</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="success" plain icon="Edit" :disabled="single" @click="handleUpdate" v-hasPermi="['device:device:edit']">修改</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="danger" plain icon="Delete" :disabled="multiple" @click="handleDelete" v-hasPermi="['device:device:remove']">删除</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="warning" plain icon="Download" @click="handleExport" v-hasPermi="['device:device:export']">导出</el-button>
      </el-col>
      <right-toolbar v-model:showSearch="showSearch" @queryTable="getList" :columns="columns"></right-toolbar>
    </el-row>

    <el-table v-loading="loading" :data="deviceList" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="50" align="center" />
      <el-table-column label="设备ID" align="center" key="deviceId" prop="deviceId" v-if="columns[0].visible" />
      <el-table-column label="设备编号" align="center" key="deviceCode" prop="deviceCode" v-if="columns[1].visible" :show-overflow-tooltip="true" />
      <el-table-column label="设备名称" align="center" key="deviceName" prop="deviceName" v-if="columns[2].visible" :show-overflow-tooltip="true" />

      <el-table-column label="所属分组" align="center" key="groupName" prop="groupName" v-if="columns[3].visible" :show-overflow-tooltip="true" />
      <el-table-column label="油箱油量(%)" align="center" key="oilLevel" prop="oilLevel" v-if="columns[4].visible" />
      <el-table-column label="状态" align="center" key="status" v-if="columns[5].visible">
        <template #default="scope">
          <el-tag :type="scope.row.status === '0' ? 'success' : (scope.row.status === '1' ? 'danger' : 'info')">
            {{ scope.row.status === '0' ? '正常' : (scope.row.status === '1' ? '故障' : '离线') }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="创建时间" align="center" prop="createTime" v-if="columns[6].visible" width="160">
        <template #default="scope">
          <span>{{ parseTime(scope.row.createTime) }}</span>
        </template>
      </el-table-column>
      <el-table-column label="操作" align="center" width="200" class-name="small-padding fixed-width">
        <template #default="scope">
          <el-tooltip content="修改" placement="top">
            <el-button link type="primary" icon="Edit" @click="handleUpdate(scope.row)" v-hasPermi="['device:device:edit']"></el-button>
          </el-tooltip>
          <el-tooltip content="删除" placement="top">
            <el-button link type="primary" icon="Delete" @click="handleDelete(scope.row)" v-hasPermi="['device:device:remove']"></el-button>
          </el-tooltip>
          <el-tooltip content="查看基桩" placement="top">
            <el-button link type="primary" icon="List" @click="handleViewPiles(scope.row)"></el-button>
          </el-tooltip>
          <el-tooltip content="油量历史" placement="top">
            <el-button link type="primary" icon="DataAnalysis" @click="handleOilHistory(scope.row)"></el-button>
          </el-tooltip>
          <el-tooltip content="完整数据" placement="top">
            <el-button link type="primary" icon="View" @click="handleViewFullData(scope.row)"></el-button>
          </el-tooltip>
          <el-tooltip content="远程配置" placement="top">
            <el-button link type="primary" icon="Setting" @click="handleRemoteConfig(scope.row)"></el-button>
          </el-tooltip>
        </template>
      </el-table-column>
    </el-table>
    
    <pagination v-show="total > 0" :total="total" v-model:page="queryParams.pageNum" v-model:limit="queryParams.pageSize" @pagination="getList" />

    <!-- 添加或修改设备对话框 -->
    <el-dialog :title="remoteConfigTitle" v-model="remoteConfigOpen" width="600px" append-to-body>
      <el-form :model="remoteConfigForm" ref="remoteConfigRef" label-width="120px">
        <el-form-item label="设备SN" prop="deviceSn">
          <el-input v-model="remoteConfigForm.deviceSn" placeholder="请输入设备SN" :disabled="true" />
        </el-form-item>
        <el-form-item label="温度下限" prop="tempLow">
          <el-input-number v-model="remoteConfigForm.tempLow" :min="-100" :max="100" :precision="0" />
        </el-form-item>
        <el-form-item label="温度上限" prop="tempHigh">
          <el-input-number v-model="remoteConfigForm.tempHigh" :min="-100" :max="100" :precision="0" />
        </el-form-item>
        <el-form-item label="CO浓度上限" prop="coLimit">
          <el-input-number v-model="remoteConfigForm.coLimit" :min="0" :max="1000" :precision="0" />
        </el-form-item>
        <el-form-item label="油量下限" prop="oilLow">
          <el-input-number v-model="remoteConfigForm.oilLow" :min="0" :max="100" :precision="0" />
        </el-form-item>
        <el-form-item label="上传频率(次/天)" prop="uploadFrequency">
          <el-input-number v-model="remoteConfigForm.uploadFrequency" :min="1" :max="24" :precision="0" />
        </el-form-item>
        <!-- <el-form-item label="配置内容" prop="configContent">
          <el-input v-model="remoteConfigForm.configContent" type="textarea" :rows="10" placeholder="请输入JSON格式的配置内容" />
        </el-form-item> -->
      </el-form>
      <template #footer>
        <div class="dialog-footer">
          <el-button type="primary" @click="submitRemoteConfig">确 定</el-button>
          <el-button @click="cancelRemoteConfig">取 消</el-button>
        </div>
      </template>
    </el-dialog>

    <el-dialog :title="title" v-model="open" width="500px" append-to-body>
      <el-form :model="form" :rules="formRules" ref="deviceRef" label-width="80px">
        <el-form-item label="所属分组" prop="groupId">
          <el-select v-model="form.groupId" placeholder="请选择所属分组" style="width: 100%">
            <el-option 
              v-for="group in groupOptions"
              :key="group.groupId"
              :label="group.groupName"
              :value="group.groupId"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="设备编号" prop="deviceCode">
          <el-input v-model="form.deviceCode" placeholder="请输入设备编号" maxlength="30" />
        </el-form-item>
        <el-form-item label="设备名称" prop="deviceName">
          <el-input v-model="form.deviceName" placeholder="请输入设备名称" maxlength="30" />
        </el-form-item>

        <el-form-item label="油箱油量" prop="oilLevel">
          <el-input-number v-model="form.oilLevel" :min="0" :max="100" :precision="2" style="width: 100%" />
        </el-form-item>
        <el-form-item label="经度" prop="longitude">
          <el-input v-model="form.longitude" placeholder="请输入经度" :disabled="form.deviceId !== undefined" />
        </el-form-item>
        <el-form-item label="纬度" prop="latitude">
          <el-input v-model="form.latitude" placeholder="请输入纬度" :disabled="form.deviceId !== undefined" />
        </el-form-item>
        <el-form-item label="备注" prop="remark">
          <el-input v-model="form.remark" type="textarea" placeholder="请输入内容" />
        </el-form-item>
      </el-form>
      <template #footer>
        <div class="dialog-footer">
          <el-button type="primary" @click="submitForm">确 定</el-button>
          <el-button @click="cancel">取 消</el-button>
        </div>
      </template>
    </el-dialog>

    <!-- 查看设备完整数据对话框 -->
    <el-dialog :title="'设备完整数据'" v-model="fullDataOpen" width="80%" append-to-body>
      <el-tabs v-model="activeTab" type="border-card">
        <el-tab-pane label="数据概览" name="overview">
          <el-descriptions :column="2" border>
            <el-descriptions-item label="设备ID">{{ fullData.device?.deviceId }}</el-descriptions-item>
            <el-descriptions-item label="设备名称">{{ fullData.device?.deviceName }}</el-descriptions-item>

            <el-descriptions-item label="设备编号">{{ fullData.device?.deviceCode }}</el-descriptions-item>
            <el-descriptions-item label="所属分组">{{ fullData.device?.groupName }}</el-descriptions-item>
            <el-descriptions-item label="油箱油量(%)">{{ fullData.device?.oilLevel }}</el-descriptions-item>
            <el-descriptions-item label="状态">
              <el-tag :type="fullData.device?.status === '0' ? 'success' : (fullData.device?.status === '1' ? 'danger' : 'info')">
                {{ fullData.device?.status === '0' ? '正常' : (fullData.device?.status === '1' ? '故障' : '离线') }}
              </el-tag>
            </el-descriptions-item>
            <el-descriptions-item label="基桩数量">{{ fullData.piles?.length || 0 }}</el-descriptions-item>
          </el-descriptions>
          <div style="margin: 20px 0;">
            <el-button type="primary" @click="setupWebSocket">实时数据监控</el-button>
            <el-button type="success" @click="requestLatestData" v-if="wsConnected">刷新数据</el-button>
            <el-button type="danger" @click="closeWebSocketConnection" v-if="wsConnected">关闭连接</el-button>
            <el-tag type="success" v-if="wsConnected" style="margin-left: 10px;">WebSocket连接已建立</el-tag>
            <el-tag type="info" v-else style="margin-left: 10px;">WebSocket未连接</el-tag>
          </div>
        </el-tab-pane>
        <el-tab-pane label="基桩列表" name="piles">
          <el-table :data="fullData.piles" style="width: 100%">
            <el-table-column prop="pile.pileId" label="基桩ID" width="100" />
            <el-table-column label="室内温度(℃)" width="120">
              <template #default="scope">
                {{ scope.row.latestIndoor?.indoorTemp }}
              </template>
            </el-table-column>
            <el-table-column label="室内湿度(%)" width="120">
              <template #default="scope">
                {{ scope.row.latestIndoor?.indoorHumidity }}
              </template>
            </el-table-column>
            <el-table-column label="CO浓度(ppm)" width="120">
              <template #default="scope">
                {{ scope.row.latestIndoor?.coLevel }}
              </template>
            </el-table-column>
            <el-table-column label="点位数量" width="100">
              <template #default="scope">
                {{ scope.row.points?.length || 0 }}
              </template>
            </el-table-column>
            <el-table-column label="操作" width="100">
              <template #default="scope">
                <el-button type="text" @click="activePileIndex = scope.$index; activeTab = 'points'">查看点位</el-button>
              </template>
            </el-table-column>
          </el-table>
        </el-tab-pane>
        <el-tab-pane label="油量历史" name="oilHistory">
          <el-table :data="oilHistoryList" style="width: 100%">
            <el-table-column prop="oilId" label="记录ID" width="80" />
            <el-table-column prop="deviceName" label="设备名称" />
            <el-table-column prop="oilLevel" label="油箱油量(%)" />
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
        </el-tab-pane>
        <el-tab-pane label="点位数据" name="points">
          <template v-if="activePile">
            <el-descriptions :column="2" border style="margin-bottom: 20px;">
              <el-descriptions-item label="基桩ID">{{ activePile.pile?.pileId }}</el-descriptions-item>
              <el-descriptions-item label="基桩名称">{{ activePile.pile?.pileName }}</el-descriptions-item>
            </el-descriptions>
            <el-table :data="activePile.points" style="width: 100%">
              <el-table-column prop="point.pointId" label="点位ID" width="80" />
              <el-table-column prop="point.pointName" label="点位名称" />
              <el-table-column prop="point.pointCode" label="点位编号" />
              <el-table-column prop="point.concreteTemp" label="混凝土温度(℃)" />
              <el-table-column prop="point.batteryLevel" label="电量(%)" />
              <el-table-column label="状态" width="100">
                <template #default="scope">
                  <el-tag :type="scope.row.point.status === '0' ? 'success' : 'danger'">
                    {{ scope.row.point.status === '0' ? '正常' : '异常' }}
                  </el-tag>
                </template>
              </el-table-column>
              <el-table-column label="最新传感器数据" width="250">
                <template #default="scope">
                  <div v-if="scope.row.latestData">
                    <div>温度: {{ scope.row.latestData.temperature }}℃</div>
                    <div>湿度: {{ scope.row.latestData.humidity }}%</div>
                    <div>采集时间: {{ parseTime(scope.row.latestData.collectTime) }}</div>
                  </div>
                  <div v-else>无数据</div>
                </template>
              </el-table-column>
            </el-table>
          </template>
          <el-empty v-else description="请先选择一个基桩"></el-empty>
        </el-tab-pane>
        <el-tab-pane label="数据JSON" name="json">
          <pre style="max-height: 500px; overflow: auto; background-color: #f5f5f5; padding: 10px; border-radius: 5px;">{{ fullDataJson }}</pre>
        </el-tab-pane>
      </el-tabs>
      <template #footer>
        <div class="dialog-footer">
          <el-button @click="fullDataOpen = false">关闭</el-button>
        </div>
      </template>
    </el-dialog>

    <!-- 添加油量历史数据对话框 -->
    <el-dialog :title="'设备油量历史数据'" v-model="oilHistoryOpen" width="70%" append-to-body>
      <div class="mb20">
        <el-descriptions :column="1" border>
          <el-descriptions-item label="设备名称">{{ currentDevice?.deviceName }}</el-descriptions-item>
        </el-descriptions>
      </div>
      <el-table v-loading="oilLoading" :data="oilHistoryList" style="width: 100%">
        <el-table-column prop="oilId" label="记录ID" width="80" />
        <el-table-column prop="deviceName" label="设备名称" />
        <el-table-column prop="oilLevel" label="油箱油量(%)" />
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
          <el-button @click="oilHistoryOpen = false">关闭</el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup name="Device">
import { listDevice, getDevice, delDevice, addDevice, updateDevice, getDeviceOilHistory, setupDevice,getDeviceSetup } from "@/api/device/device";
import { listDeviceGroup } from "@/api/device/group";
import { getDeviceFullData } from "@/api/device/deviceData";
import { createDeviceWebSocket, subscribeDeviceData, requestDeviceData, closeWebSocket } from "@/api/device/webSocket";

const router = useRouter();
const { proxy } = getCurrentInstance();

const deviceList = ref([]);
const open = ref(false);
const loading = ref(true);
const showSearch = ref(true);
const ids = ref([]);
const single = ref(true);
const multiple = ref(true);
const total = ref(0);
const title = ref("");
const dateRange = ref([]);
const groupOptions = ref([]);

// 列显隐信息
const columns = ref([
  { key: 0, label: `设备ID`, visible: true },
  { key: 1, label: `设备编号`, visible: true },
  { key: 2, label: `设备名称`, visible: true },
  { key: 3, label: `所属分组`, visible: true },
  { key: 4, label: `油箱油量(%)`, visible: true },
  { key: 5, label: `状态`, visible: true },
  { key: 6, label: `创建时间`, visible: true },

]);

const data = reactive({
  form: {},
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    deviceCode: undefined,
    deviceName: undefined,
    groupId: undefined,
    groupName: undefined,
    status: undefined,

  },
  rules: {
    groupId: [
      { required: true, message: "所属分组不能为空", trigger: "change" }
    ],
    deviceCode: [
      { required: true, message: "设备编号不能为空", trigger: "blur" },
      { min: 2, max: 30, message: "设备编号长度必须介于 2 和 30 之间", trigger: "blur" }
    ],
    deviceName: [
      { required: true, message: "设备名称不能为空", trigger: "blur" },
      { min: 2, max: 30, message: "设备名称长度必须介于 2 和 30 之间", trigger: "blur" }
    ],

    status: [
      { required: true, message: "设备状态不能为空", trigger: "change" }
    ]
  }
});

const { queryParams, form, rules: formRules } = toRefs(data);

// 设备完整数据
const fullDataOpen = ref(false);
const fullData = ref({});
const fullDataJson = ref('');
const activeTab = ref('overview');
const activePileIndex = ref(-1);
const activePile = computed(() => {
  if (activePileIndex.value >= 0 && fullData.value.piles && fullData.value.piles.length > activePileIndex.value) {
    return fullData.value.piles[activePileIndex.value];
  }
  return null;
});

// WebSocket相关
const ws = ref(null);
const wsConnected = ref(false);

// 油量历史相关
const oilHistoryOpen = ref(false);
const oilLoading = ref(false);
const oilHistoryList = ref([]);
const currentDevice = ref(null);

// 远程配置相关
const remoteConfigOpen = ref(false);
const remoteConfigTitle = ref('');
const remoteConfigForm = ref({
  deviceSn: '',
  configContent: '',
  tempLow: undefined,
  tempHigh: undefined,
  coLimit: undefined,
  oilLow: undefined,
  uploadFrequency: undefined
});

// 远程配置规则
const remoteConfigRules = {
  tempLow: [
    { required: true, message: '温度下限不能为空', trigger: 'blur' }
  ],
  tempHigh: [
    { required: true, message: '温度上限不能为空', trigger: 'blur' }
  ],
  coLimit: [
    { required: true, message: 'CO浓度上限不能为空', trigger: 'blur' }
  ],
  oilLow: [
    { required: true, message: '油量下限不能为空', trigger: 'blur' }
  ],
  uploadFrequency: [
    { required: true, message: '上传频率不能为空', trigger: 'blur' }
  ],
  configContent: [
    { required: true, message: '配置内容不能为空', trigger: 'blur' },
    { validator: validateJson, trigger: 'blur' }
  ]
};


// JSON验证器
function validateJson(rule, value, callback) {
  try {
    JSON.parse(value);
    callback();
  } catch (e) {
    callback(new Error('请输入有效的JSON格式'));
  }
}

// 远程配置提交
function submitRemoteConfig() {
  proxy.$refs['remoteConfigRef'].validate(valid => {
    if (valid) {
      // 根据deviceSn判断是新增还是修改
      if (remoteConfigForm.value.deviceSn) {
        // 调用修改接口
        setupDevice(remoteConfigForm.value).then(response => {
          proxy.$modal.msgSuccess('设备配置更新成功');
          remoteConfigOpen.value = false;
        }).catch(error => {
          proxy.$modal.msgError('设备配置更新失败: ' + error.message);
        });
      } else {
        // 调用新增接口 (理论上不会走到这里，因为deviceSn是必填且disabled)
        proxy.$modal.msgError('设备SN不能为空');
      }
    }
  });
}

// 取消远程配置
function cancelRemoteConfig() {
  remoteConfigOpen.value = false;
  resetRemoteConfigForm();
}

// 重置远程配置表单
function resetRemoteConfigForm() {
  remoteConfigForm.value = {
    deviceSn: '',
    configContent: '',
    tempLow: undefined,
    tempHigh: undefined,
    coLimit: undefined,
    oilLow: undefined,
    uploadFrequency: undefined
  };
  proxy.resetForm('remoteConfigRef');
}


/** 查询设备列表 */
function getList() {
  loading.value = true;
  listDevice(proxy.addDateRange(queryParams.value, dateRange.value)).then(response => {
    deviceList.value = response.rows;
    total.value = response.total;
    loading.value = false;
  });
}

/** 查询分组下拉数据 */
function getGroupOptions() {
  listDeviceGroup().then(response => {
    groupOptions.value = response.rows;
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
    deviceId: undefined,
    groupId: undefined,
    deviceCode: undefined,
    deviceName: undefined,
    oilLevel: 0,
    latitude: undefined,
    longitude: undefined,
    status: "0",
    remark: undefined,

  };
  proxy.resetForm("formRules");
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
  handleQuery();
}

/** 多选框选中数据 */
function handleSelectionChange(selection) {
  ids.value = selection.map(item => item.deviceId);
  single.value = selection.length != 1;
  multiple.value = !selection.length;
}

/** 新增按钮操作 */
function handleAdd() {
  reset();
  getGroupOptions();
  open.value = true;
  title.value = "添加设备";
}

/** 修改按钮操作 */
function handleUpdate(row) {
  reset();
  getGroupOptions();
  const deviceId = row.deviceId || ids.value[0];
  getDevice(deviceId).then(response => {
    form.value = response.data;
    open.value = true;
    title.value = "修改设备";
  });
}

/** 提交按钮 */
function submitForm() {
  proxy.$refs["deviceRef"].validate(valid => {
    if (valid) {
      if (form.value.deviceId != undefined) {
        updateDevice(form.value).then(response => {
          proxy.$modal.msgSuccess("修改成功");
          open.value = false;
          getList();
        });
      } else {
        addDevice(form.value).then(response => {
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
  const deviceIds = row.deviceId || ids.value;
  proxy.$modal.confirm('是否确认删除设备编号为"' + deviceIds + '"的数据项？').then(function() {
    return delDevice(deviceIds);
  }).then(() => {
    getList();
    proxy.$modal.msgSuccess("删除成功");
  }).catch(() => {});
}

/** 导出按钮操作 */
function handleExport() {
  proxy.download("device/device/export", {
    ...queryParams.value
  }, `device_${new Date().getTime()}.xlsx`);
}

/** 查看基桩按钮操作 */
function handleViewPiles(row) {
  router.push({ 
    path: '/device/pile', 
    query: { 
      deviceId: row.deviceId,
      deviceName: row.deviceName 
    }
  });
}

/** 查看设备完整信息按钮操作 */
function handleViewFullData(row) {
  fullDataOpen.value = true;
  activeTab.value = 'overview';
  
  // 获取设备完整数据
  getDeviceFullData(row.deviceId).then(response => {
    fullData.value = response.data;
    fullDataJson.value = JSON.stringify(response.data, null, 2);
    activePileIndex.value = null;
    activePile.value = null;
    
    // 同时获取设备油量历史数据
    getDeviceOilHistory(row.deviceId).then(response => {
      oilHistoryList.value = response.rows;
    });
  });
}

/** 设置WebSocket连接 */
function setupWebSocket() {
  if (ws.value && ws.value.readyState === 1) {
    proxy.$modal.msgInfo("WebSocket连接已经存在");
    return;
  }
  
  const deviceId = fullData.value.device?.deviceId;
  if (!deviceId) {
    proxy.$modal.msgError("设备ID不能为空");
    return;
  }
  
  // 创建WebSocket连接
  ws.value = createDeviceWebSocket(
    deviceId,
    handleWebSocketMessage,
    handleWebSocketOpen,
    handleWebSocketClose,
    handleWebSocketError
  );
}

/** 处理WebSocket消息 */
function handleWebSocketMessage(data) {
  fullData.value = data;
  fullDataJson.value = JSON.stringify(data, null, 2);
  proxy.$modal.msgSuccess("已收到最新设备数据");
}

/** 处理WebSocket连接打开 */
function handleWebSocketOpen() {
  wsConnected.value = true;
  proxy.$modal.msgSuccess("WebSocket连接已建立");
}

/** 处理WebSocket连接关闭 */
function handleWebSocketClose() {
  wsConnected.value = false;
  ws.value = null;
}

/** 处理WebSocket连接错误 */
function handleWebSocketError(error) {
  wsConnected.value = false;
  ws.value = null;
  proxy.$modal.msgError("WebSocket连接错误");
}

/** 请求最新数据 */
function requestLatestData() {
  if (ws.value && wsConnected.value) {
    const deviceId = fullData.value.device?.deviceId;
    requestDeviceData(ws.value, deviceId);
  } else {
    proxy.$modal.msgError("WebSocket未连接");
  }
}

/** 关闭WebSocket连接 */
function closeWebSocketConnection() {
  if (ws.value) {
    closeWebSocket(ws.value);
    ws.value = null;
    wsConnected.value = false;
    proxy.$modal.msgInfo("WebSocket连接已关闭");
  }
}

/** 组件销毁前关闭WebSocket连接 */
onBeforeUnmount(() => {
  if (ws.value) {
    closeWebSocket(ws.value);
    ws.value = null;
  }
});

/** 处理查看油量历史 */
function handleOilHistory(row) {
  currentDevice.value = row;
  oilHistoryOpen.value = true;
  oilLoading.value = true;
  getDeviceOilHistory(row.deviceId).then(response => {
    oilHistoryList.value = response.rows;
    oilLoading.value = false;
  });
}

/** 处理远程配置 */
function handleRemoteConfig(row) {
  resetRemoteConfigForm();
  remoteConfigOpen.value = true;
  remoteConfigTitle.value = '设备远程配置 - ' + row.deviceName;
  remoteConfigForm.value.deviceSn = row.deviceCode; // 假设deviceCode就是deviceSn
  getDeviceSetup(row.deviceCode).then(response => {
    remoteConfigForm.value.configContent = JSON.stringify(response.data, null, 2);
    remoteConfigForm.value.tempLow = response.data.tempLow;
    remoteConfigForm.value.tempHigh = response.data.tempHigh;
    remoteConfigForm.value.coLimit = response.data.coLimit;
    remoteConfigForm.value.oilLow = response.data.oilLow;
    remoteConfigForm.value.uploadFrequency = response.data.uploadFrequency;
  });
}

getList();
</script>