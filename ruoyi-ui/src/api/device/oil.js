import request from '@/utils/request'

// 查询设备油量记录列表
export function listDeviceOil(query) {
  return request({
    url: '/device/oil/list',
    method: 'get',
    params: query
  })
}

// 查询设备油量记录详细
export function getDeviceOil(oilId) {
  return request({
    url: '/device/oil/' + oilId,
    method: 'get'
  })
}

// 获取设备最新油量记录
export function getLatestDeviceOil(deviceId) {
  return request({
    url: '/device/oil/latest/' + deviceId,
    method: 'get'
  })
}

// 新增设备油量记录
export function addDeviceOil(data) {
  return request({
    url: '/device/oil',
    method: 'post',
    data: data
  })
}

// 修改设备油量记录
export function updateDeviceOil(data) {
  return request({
    url: '/device/oil',
    method: 'put',
    data: data
  })
}

// 删除设备油量记录
export function delDeviceOil(oilId) {
  return request({
    url: '/device/oil/' + oilId,
    method: 'delete'
  })
} 