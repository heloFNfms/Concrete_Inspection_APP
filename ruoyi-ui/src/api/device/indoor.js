import request from '@/utils/request'

// 查询基桩室内环境记录列表
export function listPileIndoor(query) {
  return request({
    url: '/device/indoor/list',
    method: 'get',
    params: query
  })
}

// 查询基桩室内环境记录详细
export function getPileIndoor(indoorId) {
  return request({
    url: '/device/indoor/' + indoorId,
    method: 'get'
  })
}

// 获取基桩最新室内环境记录
export function getLatestPileIndoor(pileId) {
  return request({
    url: '/device/indoor/latest/' + pileId,
    method: 'get'
  })
}

// 新增基桩室内环境记录
export function addPileIndoor(data) {
  return request({
    url: '/device/indoor',
    method: 'post',
    data: data
  })
}

// 修改基桩室内环境记录
export function updatePileIndoor(data) {
  return request({
    url: '/device/indoor',
    method: 'put',
    data: data
  })
}

// 删除基桩室内环境记录
export function delPileIndoor(indoorId) {
  return request({
    url: '/device/indoor/' + indoorId,
    method: 'delete'
  })
} 