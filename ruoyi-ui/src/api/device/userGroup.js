import request from '@/utils/request'

// 查询用户设备分组关联列表
export function listUserGroup(query) {
  return request({
    url: '/device/user/group/list',
    method: 'get',
    params: query
  })
}

// 查询用户设备分组关联详细
export function getUserGroup(relationId) {
  return request({
    url: '/device/user/group/' + relationId,
    method: 'get'
  })
}

// 新增用户设备分组关联
export function addUserGroup(data) {
  return request({
    url: '/device/user/group',
    method: 'post',
    data: data
  })
}

// 修改用户设备分组关联
export function updateUserGroup(data) {
  return request({
    url: '/device/user/group',
    method: 'put',
    data: data
  })
}

// 删除用户设备分组关联
export function delUserGroup(relationId) {
  return request({
    url: '/device/user/group/' + relationId,
    method: 'delete'
  })
}

// 批量保存用户设备分组关联
export function batchSaveUserGroup(data) {
  return request({
    url: '/device/user/group/batchSave',
    method: 'post',
    data: data
  })
}

// 获取用户关联的设备分组ID列表
export function getGroupIdsByUserId(userId) {
  return request({
    url: '/device/user/group/groupIds/' + userId,
    method: 'get'
  })
}

// 删除设备分组的所有关联用户
export function deleteUserGroupByGroupId(groupId) {
  return request({
    url: '/device/user/group/deleteByGroupId/' + groupId,
    method: 'delete'
  })
} 