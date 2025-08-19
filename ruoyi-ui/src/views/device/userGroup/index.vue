<template>
  <div class="app-container">
    <el-form :model="queryParams" ref="queryForm" :inline="true" v-show="showSearch" label-width="68px">
      <el-form-item label="用户名称" prop="userName">
        <el-input v-model="queryParams.userName" placeholder="请输入用户名称" clearable style="width: 240px" @keyup.enter="handleQuery" />
      </el-form-item>
      <el-form-item label="分组名称" prop="groupName">
        <el-input v-model="queryParams.groupName" placeholder="请输入分组名称" clearable style="width: 240px" @keyup.enter="handleQuery" />
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="Search" @click="handleQuery">搜索</el-button>
        <el-button icon="Refresh" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button type="primary" plain icon="Plus" @click="handleAdd" v-hasPermi="['device:user:group:add']">新增</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="success" plain icon="Edit" :disabled="single" @click="handleUpdate" v-hasPermi="['device:user:group:edit']">修改</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="danger" plain icon="Delete" :disabled="multiple" @click="handleDelete" v-hasPermi="['device:user:group:remove']">删除</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="warning" plain icon="Download" @click="handleExport" v-hasPermi="['device:user:group:export']">导出</el-button>
      </el-col>
      <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
    </el-row>

    <el-table v-loading="loading" :data="userGroupList" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="55" align="center" />
      <el-table-column label="关联ID" align="center" key="relationId" prop="relationId" v-if="columns[0].visible" width="80" />
      <el-table-column label="用户名称" align="center" key="userName" prop="userName" v-if="columns[1].visible" />
      <el-table-column label="分组名称" align="center" key="groupName" prop="groupName" v-if="columns[2].visible" />
      <el-table-column label="操作" align="center" class-name="small-padding fixed-width">
        <template #default="scope">
          <el-button link type="primary" icon="Edit" @click="handleUpdate(scope.row)" v-hasPermi="['device:user:group:edit']"></el-button>
          <el-button link type="primary" icon="Delete" @click="handleDelete(scope.row)" v-hasPermi="['device:user:group:remove']"></el-button>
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

    <!-- 添加或修改用户设备分组关联对话框 -->
    <el-dialog :title="title" v-model="open" width="500px" append-to-body>
      <el-form :model="form" :rules="rules" ref="userGroupRef" label-width="80px">
        <el-form-item label="用户" prop="userId">
          <el-select v-model="form.userId" placeholder="请选择用户" clearable style="width: 100%">
            <el-option
              v-for="item in userOptions"
              :key="item.userId"
              :label="item.userName"
              :value="item.userId"
            ></el-option>
          </el-select>
        </el-form-item>
        <el-form-item label="设备分组" prop="groupId">
          <el-select v-model="form.groupId" placeholder="请选择设备分组" clearable style="width: 100%">
            <el-option
              v-for="item in groupOptions"
              :key="item.groupId"
              :label="item.groupName"
              :value="item.groupId"
            ></el-option>
          </el-select>
        </el-form-item>
        <el-form-item label="备注" prop="remark">
          <el-input v-model="form.remark" type="textarea" placeholder="请输入备注"></el-input>
        </el-form-item>
      </el-form>
      <div slot="footer" class="dialog-footer">
        <el-button type="primary" @click="submitForm">确 定</el-button>
        <el-button @click="cancel">取 消</el-button>
      </div>
    </el-dialog>
  </div>
</template>

<script setup name="UserGroup">
import { listUserGroup, getUserGroup, delUserGroup, addUserGroup, updateUserGroup } from "@/api/device/userGroup";
import { listUser } from "@/api/system/user";
import { listDeviceGroup } from "@/api/device/group";

const { proxy } = getCurrentInstance();

const userGroupList = ref([]);
const userOptions = ref([]);
const groupOptions = ref([]);
const open = ref(false);
const loading = ref(true);
const showSearch = ref(true);
const ids = ref([]);
const single = ref(true);
const multiple = ref(true);
const total = ref(0);
const title = ref("");

const data = reactive({
  form: {},
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    userId: undefined,
    groupId: undefined,
    userName: undefined,
    groupName: undefined
  },
  rules: {
    userId: [
      { required: true, message: "用户ID不能为空", trigger: "change" }
    ],
    groupId: [
      { required: true, message: "分组ID不能为空", trigger: "change" }
    ]
  },
  columns: [
    { key: 0, label: `关联ID`, visible: false },
    { key: 1, label: `用户名称`, visible: true },
    { key: 2, label: `分组名称`, visible: true }
  ]
});

const { queryParams, form, rules, columns } = toRefs(data);

/** 查询用户设备分组关联列表 */
function getList() {
  loading.value = true;
  listUserGroup(queryParams.value).then(response => {
    userGroupList.value = response.rows;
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
    relationId: undefined,
    userId: undefined,
    groupId: undefined,
    remark: undefined
  };
  proxy.resetForm("userGroupRef");
}

/** 搜索按钮操作 */
function handleQuery() {
  queryParams.value.pageNum = 1;
  getList();
}

/** 重置按钮操作 */
function resetQuery() {
  proxy.resetForm("queryForm");
  handleQuery();
}

/** 多选框选中数据 */
function handleSelectionChange(selection) {
  ids.value = selection.map(item => item.relationId);
  single.value = selection.length !== 1;
  multiple.value = !selection.length;
}

/** 新增按钮操作 */
function handleAdd() {
  reset();
  loadOptions();
  open.value = true;
  title.value = "添加用户设备分组关联";
}

/** 修改按钮操作 */
function handleUpdate(row) {
  reset();
  loadOptions();
  const relationId = row.relationId || ids.value[0];
  getUserGroup(relationId).then(response => {
    form.value = response.data;
    open.value = true;
    title.value = "修改用户设备分组关联";
  });
}

/** 加载选项数据 */
function loadOptions() {
  listUser().then(response => {
    userOptions.value = response.rows;
  });
  listDeviceGroup().then(response => {
    groupOptions.value = response.rows;
  });
}

/** 提交按钮 */
function submitForm() {
  proxy.$refs["userGroupRef"].validate(valid => {
    if (valid) {
      if (form.value.relationId != undefined) {
        updateUserGroup(form.value).then(response => {
          proxy.$modal.msgSuccess("修改成功");
          open.value = false;
          getList();
        });
      } else {
        addUserGroup(form.value).then(response => {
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
  const relationIds = row.relationId || ids.value;
  proxy.$modal.confirm('是否确认删除用户设备分组关联编号为"' + relationIds + '"的数据项？').then(function() {
    return delUserGroup(relationIds);
  }).then(() => {
    getList();
    proxy.$modal.msgSuccess("删除成功");
  }).catch(() => {});
}

/** 导出按钮操作 */
function handleExport() {
  proxy.download("device/user/group/export", {
    ...queryParams.value
  }, `user_group_${new Date().getTime()}.xlsx`);
}

getList();
</script> 