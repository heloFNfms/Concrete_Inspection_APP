import request from '@/utils/request'

// 获取设备完整数据（设备、基桩、点位）
export function getDeviceFullData(deviceId) {
  return request({
    url: '/device/ws/device/' + deviceId,
    method: 'get',
    timeout: 30000 // 增加超时时间为30秒
  })
}

// 广播设备数据更新
export function broadcastDeviceData(deviceId) {
  return request({
    url: '/device/ws/broadcast/' + deviceId,
    method: 'post',
    timeout: 20000 // 增加超时时间为20秒
  })
} 

// 根据基桩ID获取每个orderNum的最新点位数据
export function getLatestPilePoints(pileId) {
  return request({
    url: '/device/point/listLatestByPileId',
    method: 'get',
    params: { pileId },
    timeout: 15000 // 设置15秒超时
  })
} 