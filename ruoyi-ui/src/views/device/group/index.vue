<template>
  <div class="app-container">
    <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch" label-width="68px">
      <el-form-item label="分组名称" prop="groupName">
        <el-input v-model="queryParams.groupName" placeholder="请输入分组名称" clearable style="width: 240px" @keyup.enter="handleQuery" />
      </el-form-item>
      <el-form-item label="分组描述" prop="groupDesc">
        <el-input v-model="queryParams.groupDesc" placeholder="请输入分组描述" clearable style="width: 240px" @keyup.enter="handleQuery" />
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
        <el-button type="primary" plain icon="Plus" @click="handleAdd" v-hasPermi="['device:group:add']">新增</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="success" plain icon="Edit" :disabled="single" @click="handleUpdate" v-hasPermi="['device:group:edit']">修改</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="danger" plain icon="Delete" :disabled="multiple" @click="handleDelete" v-hasPermi="['device:group:remove']">删除</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="warning" plain icon="Download" @click="handleExport" v-hasPermi="['device:group:export']">导出</el-button>
      </el-col>
      <right-toolbar v-model:showSearch="showSearch" @queryTable="getList" :columns="columns"></right-toolbar>
    </el-row>

    <el-table v-loading="loading" :data="groupList" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="50" align="center" />
      <el-table-column label="分组ID" align="center" key="groupId" prop="groupId" v-if="columns[0].visible" />
      <el-table-column label="分组名称" align="center" key="groupName" prop="groupName" v-if="columns[1].visible" :show-overflow-tooltip="true" />
      <el-table-column label="分组描述" align="center" key="groupDesc" prop="groupDesc" v-if="columns[2].visible" :show-overflow-tooltip="true" />
      <el-table-column label="创建时间" align="center" prop="createTime" v-if="columns[3].visible" width="160">
        <template #default="scope">
          <span>{{ parseTime(scope.row.createTime) }}</span>
        </template>
      </el-table-column>
      <el-table-column label="操作" align="center" width="280" class-name="small-padding fixed-width">
        <template #default="scope">
          <el-tooltip content="修改" placement="top">
            <el-button link type="primary" icon="Edit" @click="handleUpdate(scope.row)" v-hasPermi="['device:group:edit']"></el-button>
          </el-tooltip>
          <el-tooltip content="删除" placement="top">
            <el-button link type="primary" icon="Delete" @click="handleDelete(scope.row)" v-hasPermi="['device:group:remove']"></el-button>
          </el-tooltip>
          <el-tooltip content="关联用户" placement="top">
            <el-button link type="primary" icon="User" @click="handleAuthUser(scope.row)" v-hasPermi="['device:user:group:list']"></el-button>
          </el-tooltip>
          <el-tooltip content="分配设备" placement="top">
            <el-button link type="primary" icon="Monitor" @click="handleAssignDevices(scope.row)" v-hasPermi="['device:device:edit']"></el-button>
          </el-tooltip>
        </template>
      </el-table-column>
    </el-table>
    
    <pagination v-show="total > 0" :total="total" v-model:page="queryParams.pageNum" v-model:limit="queryParams.pageSize" @pagination="getList" />

    <!-- 添加或修改设备分组对话框 -->
    <el-dialog :title="title" v-model="open" width="500px" append-to-body>
      <el-form :model="form" :rules="rules" ref="groupRef" label-width="80px">
        <el-form-item label="分组名称" prop="groupName">
          <el-input v-model="form.groupName" placeholder="请输入分组名称" maxlength="30" />
        </el-form-item>
        <el-form-item label="分组描述" prop="groupDesc">
          <el-input v-model="form.groupDesc" placeholder="请输入分组描述" maxlength="50" />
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
    
    <!-- 分组关联用户对话框 -->
    <el-dialog :title="title" v-model="openUserAuth" width="800px" top="5vh" append-to-body>
      <el-form :model="queryUserParams" ref="userQueryRef" :inline="true" label-width="68px">
        <el-form-item label="用户名称" prop="userName">
          <el-input v-model="queryUserParams.userName" placeholder="请输入用户名称" clearable style="width: 240px" 
            @keyup.enter="handleUserQuery" />
        </el-form-item>
        <el-form-item label="手机号码" prop="phonenumber">
          <el-input v-model="queryUserParams.phonenumber" placeholder="请输入手机号码" clearable style="width: 240px" 
            @keyup.enter="handleUserQuery" />
        </el-form-item>
        <el-form-item>
          <el-button type="primary" icon="Search" @click="handleUserQuery">搜索</el-button>
          <el-button icon="Refresh" @click="resetUserQuery">重置</el-button>
        </el-form-item>
      </el-form>
      
      <el-row>
        <el-transfer 
          v-model="userSelectedList"
          :titles="['可选用户', '已选用户']"
          :data="userOptions">
        </el-transfer>
      </el-row>
      
      <template #footer>
        <div class="dialog-footer">
          <el-button type="primary" @click="submitUserAuth">确 定</el-button>
          <el-button @click="cancelUserAuth">取 消</el-button>
        </div>
      </template>
    </el-dialog>
    
    <!-- 分组分配设备对话框 -->
    <el-dialog :title="title" v-model="openDeviceAssign" width="800px" top="5vh" append-to-body>
      <el-form :model="queryDeviceParams" ref="deviceQueryRef" :inline="true" label-width="68px">
        <el-form-item label="设备编号" prop="deviceCode">
          <el-input v-model="queryDeviceParams.deviceCode" placeholder="请输入设备编号" clearable style="width: 240px" 
            @keyup.enter="handleDeviceQuery" />
        </el-form-item>
        <el-form-item label="设备名称" prop="deviceName">
          <el-input v-model="queryDeviceParams.deviceName" placeholder="请输入设备名称" clearable style="width: 240px" 
            @keyup.enter="handleDeviceQuery" />
        </el-form-item>
        <el-form-item>
          <el-button type="primary" icon="Search" @click="handleDeviceQuery">搜索</el-button>
          <el-button icon="Refresh" @click="resetDeviceQuery">重置</el-button>
        </el-form-item>
      </el-form>
      
      <el-row>
        <el-transfer 
          v-model="deviceSelectedList"
          :titles="['可选设备', '已选设备']"
          :data="deviceOptions">
        </el-transfer>
      </el-row>
      
      <template #footer>
        <div class="dialog-footer">
          <el-button type="primary" @click="submitDeviceAssign">确 定</el-button>
          <el-button @click="cancelDeviceAssign">取 消</el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup name="DeviceGroup">
import { listDeviceGroup, getDeviceGroup, delDeviceGroup, addDeviceGroup, updateDeviceGroup } from "@/api/device/group";
import { listUser } from "@/api/system/user";
import { getGroupIdsByUserId, batchSaveUserGroup, deleteUserGroupByGroupId, listUserGroup } from "@/api/device/userGroup";
import { listDevice, updateDevice } from "@/api/device/device";

const { proxy } = getCurrentInstance();

const groupList = ref([]);
const open = ref(false);
const loading = ref(true);
const showSearch = ref(true);
const ids = ref([]);
const single = ref(true);
const multiple = ref(true);
const total = ref(0);
const title = ref("");
const dateRange = ref([]);

// 分组关联用户相关变量
const openUserAuth = ref(false);
const userOptions = ref([]);
const userSelectedList = ref([]);
const currentGroupId = ref(null);
const currentGroupName = ref('');
const userLoading = ref(false);

// 分组分配设备相关变量
const openDeviceAssign = ref(false);
const deviceOptions = ref([]);
const deviceSelectedList = ref([]);
const deviceLoading = ref(false);

// 列显隐信息
const columns = ref([
  { key: 0, label: `分组ID`, visible: true },
  { key: 1, label: `分组名称`, visible: true },
  { key: 2, label: `分组描述`, visible: true },
  { key: 3, label: `创建时间`, visible: true }
]);

const data = reactive({
  form: {},
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    groupName: undefined,
    groupDesc: undefined
  },
  queryUserParams: {
    pageNum: 1, 
    pageSize: 10,
    userName: undefined,
    phonenumber: undefined
  },
  queryDeviceParams: {
    pageNum: 1,
    pageSize: 1000,  // 获取更多设备
    deviceCode: undefined,
    deviceName: undefined
  },
  rules: {
    groupName: [
      { required: true, message: "分组名称不能为空", trigger: "blur" },
      { min: 2, max: 30, message: "分组名称长度必须介于 2 和 30 之间", trigger: "blur" }
    ],
    groupDesc: [
      { max: 50, message: "分组描述长度不能超过50个字符", trigger: "blur" }
    ]
  }
});

const { queryParams, queryUserParams, queryDeviceParams, form, rules } = toRefs(data);

/** 查询设备分组列表 */
function getList() {
  loading.value = true;
  listDeviceGroup(proxy.addDateRange(queryParams.value, dateRange.value)).then(response => {
    groupList.value = response.rows;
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
    groupId: undefined,
    groupName: undefined,
    groupDesc: undefined,
    remark: undefined
  };
  proxy.resetForm("groupRef");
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
  ids.value = selection.map(item => item.groupId);
  single.value = selection.length != 1;
  multiple.value = !selection.length;
}

/** 新增按钮操作 */
function handleAdd() {
  reset();
  open.value = true;
  title.value = "添加设备分组";
}

/** 修改按钮操作 */
function handleUpdate(row) {
  reset();
  const groupId = row.groupId || ids.value[0];
  getDeviceGroup(groupId).then(response => {
    form.value = response.data;
    open.value = true;
    title.value = "修改设备分组";
  });
}

/** 提交按钮 */
function submitForm() {
  proxy.$refs["groupRef"].validate(valid => {
    if (valid) {
      if (form.value.groupId != undefined) {
        updateDeviceGroup(form.value).then(response => {
          proxy.$modal.msgSuccess("修改成功");
          open.value = false;
          getList();
        });
      } else {
        addDeviceGroup(form.value).then(response => {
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
  const groupIds = row.groupId || ids.value;
  proxy.$modal.confirm('是否确认删除设备分组编号为"' + groupIds + '"的数据项？').then(function() {
    return delDeviceGroup(groupIds);
  }).then(() => {
    getList();
    proxy.$modal.msgSuccess("删除成功");
  }).catch(() => {});
}

/** 导出按钮操作 */
function handleExport() {
  proxy.download("device/group/export", {
    ...queryParams.value
  }, `group_${new Date().getTime()}.xlsx`);
}

/** 加载用户数据 */
function loadUserOptions() {
  userLoading.value = true;
  listUser(queryUserParams.value).then(response => {
    // 转换为transfer需要的格式
    userOptions.value = response.rows.map(item => {
      return {
        key: item.userId,
        label: item.userName,
        disabled: false
      };
    });
    userLoading.value = false;
    
    // 查询已经关联的用户
    if (currentGroupId.value) {
      loadSelectedUsers(currentGroupId.value);
    }
  });
}

/** 查询已关联的用户 */
function loadSelectedUsers(groupId) {
  const params = { groupId: groupId };
  listUserGroup(params).then(response => {
    // 设置已选择的用户
    userSelectedList.value = response.rows.map(item => item.userId);
  });
}

/** 授权用户操作 */
function handleAuthUser(row) {
  currentGroupId.value = row.groupId;
  currentGroupName.value = row.groupName;
  openUserAuth.value = true;
  title.value = `分配用户 - ${row.groupName}`;
  
  // 加载用户数据
  loadUserOptions();
}

/** 搜索用户按钮操作 */
function handleUserQuery() {
  loadUserOptions();
}

/** 重置用户查询参数 */
function resetUserQuery() {
  proxy.resetForm("userQueryRef");
  queryUserParams.value = {
    pageNum: 1, 
    pageSize: 10,
    userName: undefined,
    phonenumber: undefined
  };
  handleUserQuery();
}

/** 取消用户授权 */
function cancelUserAuth() {
  openUserAuth.value = false;
  userSelectedList.value = [];
  currentGroupId.value = null;
  currentGroupName.value = '';
}

/** 提交用户授权 */
function submitUserAuth() {
  if (!currentGroupId.value) {
    proxy.$modal.msgError("未选择设备分组");
    return;
  }
  
  // 构造批量保存的数据
  const userGroupList = userSelectedList.value.map(userId => {
    return {
      userId: userId,
      groupId: currentGroupId.value
    };
  });
  
  // 先删除所有关联，再批量添加
  const params = { groupId: currentGroupId.value };
  // 删除原有关联
  deleteUserGroupByGroupId(currentGroupId.value).then(() => {
    // 如果有新选择的用户，则批量添加
    if (userGroupList.length > 0) {
      batchSaveUserGroup(userGroupList).then(response => {
        proxy.$modal.msgSuccess("用户授权成功");
        openUserAuth.value = false;
        userSelectedList.value = [];
        currentGroupId.value = null;
        currentGroupName.value = '';
      });
    } else {
      proxy.$modal.msgSuccess("用户授权成功");
      openUserAuth.value = false;
      userSelectedList.value = [];
      currentGroupId.value = null;
      currentGroupName.value = '';
    }
  });
}

/** 加载设备数据 */
function loadDeviceOptions() {
  deviceLoading.value = true;
  listDevice(queryDeviceParams.value).then(response => {
    // 转换为transfer需要的格式
    deviceOptions.value = response.rows.map(item => {
      return {
        key: item.deviceId,
        label: `${item.deviceName}(${item.deviceCode})`,
        disabled: false,
        data: item // 保存完整的设备数据
      };
    });
    deviceLoading.value = false;
    
    // 查询当前分组的设备
    loadSelectedDevices(currentGroupId.value);
  });
}

/** 查询分组已有的设备 */
function loadSelectedDevices(groupId) {
  const params = {
    groupId: groupId
  };
  // 查询已分配到当前分组的设备
  listDevice(params).then(response => {
    deviceSelectedList.value = response.rows.map(item => item.deviceId);
  });
}

/** 分配设备操作 */
function handleAssignDevices(row) {
  currentGroupId.value = row.groupId;
  currentGroupName.value = row.groupName;
  openDeviceAssign.value = true;
  title.value = `分配设备 - ${row.groupName}`;
  
  // 加载设备数据
  loadDeviceOptions();
}

/** 搜索设备按钮操作 */
function handleDeviceQuery() {
  loadDeviceOptions();
}

/** 重置设备查询参数 */
function resetDeviceQuery() {
  proxy.resetForm("deviceQueryRef");
  queryDeviceParams.value = {
    pageNum: 1,
    pageSize: 1000,
    deviceCode: undefined,
    deviceName: undefined
  };
  handleDeviceQuery();
}

/** 取消设备分配 */
function cancelDeviceAssign() {
  openDeviceAssign.value = false;
  deviceSelectedList.value = [];
  currentGroupId.value = null;
  currentGroupName.value = '';
}

/** 提交设备分配 */
function submitDeviceAssign() {
  if (!currentGroupId.value) {
    proxy.$modal.msgError("未选择设备分组");
    return;
  }
  
  // 获取所有设备
  listDevice({pageSize: 10000}).then(allDevices => {
    const allDevicesMap = {};
    allDevices.rows.forEach(device => {
      allDevicesMap[device.deviceId] = device;
    });

    // 处理被移出分组的设备
    const updatePromises = [];
    allDevices.rows.forEach(device => {
      if (device.groupId == currentGroupId.value && !deviceSelectedList.value.includes(device.deviceId)) {
        // 设备原来在当前分组，但现在不在选中列表中，需要移除分组
        const updatedDevice = { ...device, groupId: null };
        updatePromises.push(updateDevice(updatedDevice));
      }
    });
    
    // 处理被添加到分组的设备
    deviceSelectedList.value.forEach(deviceId => {
      const device = allDevicesMap[deviceId];
      if (device && device.groupId != currentGroupId.value) {
        // 设备原来不在当前分组，现在需要添加到当前分组
        const updatedDevice = { ...device, groupId: currentGroupId.value };
        updatePromises.push(updateDevice(updatedDevice));
      }
    });
    
    // 等待所有更新完成
    if (updatePromises.length > 0) {
      Promise.all(updatePromises).then(() => {
        proxy.$modal.msgSuccess("设备分配成功");
        openDeviceAssign.value = false;
        deviceSelectedList.value = [];
        currentGroupId.value = null;
        currentGroupName.value = '';
      }).catch(error => {
        console.error("设备分配失败", error);
        proxy.$modal.msgError("设备分配失败");
      });
    } else {
      proxy.$modal.msgSuccess("设备分配成功");
      openDeviceAssign.value = false;
      deviceSelectedList.value = [];
      currentGroupId.value = null;
      currentGroupName.value = '';
    }
  });
}

getList();
</script> 