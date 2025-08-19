import request from '@/utils/request'

// 查询设备列表
export function listDevice(query) {
  return request({
    url: '/device/device/list',
    method: 'get',
    params: query,
    timeout: 30000 // 增加超时时间为30秒
  })
}

// 查询设备详细
export function getDevice(deviceId) {
  return request({
    url: '/device/device/' + deviceId,
    method: 'get',
    timeout: 20000 // 增加超时时间为20秒
  })
}

// 新增设备
export function addDevice(data) {
  return request({
    url: '/device/device',
    method: 'post',
    data: data
  })
}

// 修改设备
export function updateDevice(data) {
  return request({
    url: '/device/device',
    method: 'put',
    data: data
  })
}

// 删除设备
export function delDevice(deviceId) {
  return request({
    url: '/device/device/' + deviceId,
    method: 'delete'
  })
}

// 导出设备
export function exportDevice(query) {
  return request({
    url: '/device/device/export',
    method: 'get',
    params: query
  })
}

// 获取设备油量历史数据
export function getDeviceOilHistory(deviceId) {
  return request({
    url: '/device/device/oil/history/' + deviceId,
    method: 'get'
  })
}

// 设置设备远程配置
export function setupDevice(data) {
  return request({
    url: `/device/device/setup/${data.deviceSn}`,
    method: 'post',
    data: data
  })
}

// 获取设备远程配置
export function getDeviceSetup(deviceSn) {
  return request({
    url: `/device/device/setup/${deviceSn}`,
    method: 'get'
  })
}