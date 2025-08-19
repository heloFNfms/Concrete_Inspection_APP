import request from '@/utils/request'

// 查询传感器数据列表
export function listSensorData(query) {
  return request({
    url: '/device/data/list',
    method: 'get',
    params: query
  })
}

// 根据基桩ID和orderNum查询传感器数据列表
export function listSensorDataByPileIdAndOrderNum(pileId, orderNum) {
  return request({
    url: '/device/point/historyByPileIdAndOrderNum',
    method: 'get',
    params: {
      pileId: pileId,
      orderNum: orderNum
    }
  })
}

// 查询传感器数据详细
export function getSensorData(dataId) {
  return request({
    url: '/device/data/' + dataId,
    method: 'get'
  })
}

// 新增传感器数据
export function addSensorData(data) {
  return request({
    url: '/device/data',
    method: 'post',
    data: data
  })
}

// 修改传感器数据
export function updateSensorData(data) {
  return request({
    url: '/device/data',
    method: 'put',
    data: data
  })
}

// 删除传感器数据
export function delSensorData(dataId) {
  return request({
    url: '/device/data/' + dataId,
    method: 'delete'
  })
}

// 查询室内环境历史数据
export function listPileIndoorHistory(pileId) {
  return request({
    url: '/device/indoor/history/' + pileId,
    method: 'get'
  })
} 