import request from '@/utils/request'

// 查询报警记录列表
export function listAlarm(query) {
  return request({
    url: '/device/alarm/list',
    method: 'get',
    params: query
  })
}

// 查询未确认的报警记录列表
export function listUnconfirmedAlarm(query) {
  return request({
    url: '/device/alarm/unconfirmed',
    method: 'get',
    params: query
  })
}

// 查询报警记录详细信息
export function getAlarm(alarmId) {
  return request({
    url: '/device/alarm/' + alarmId,
    method: 'get'
  })
}

// 根据设备ID查询报警记录
export function getAlarmByDeviceId(deviceId) {
  return request({
    url: '/device/alarm/listByDeviceId/' + deviceId,
    method: 'get'
  })
}

// 新增报警记录
export function addAlarm(data) {
  return request({
    url: '/device/alarm',
    method: 'post',
    data: data
  })
}

// 修改报警记录
export function updateAlarm(data) {
  return request({
    url: '/device/alarm',
    method: 'put',
    data: data
  })
}

// 确认报警
export function confirmAlarm(alarmId) {
  return request({
    url: '/device/alarm/confirm/' + alarmId,
    method: 'put'
  })
}

// 删除报警记录
export function delAlarm(alarmId) {
  return request({
    url: '/device/alarm/' + alarmId,
    method: 'delete'
  })
} 