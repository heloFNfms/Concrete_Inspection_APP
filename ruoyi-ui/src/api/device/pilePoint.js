import request from '@/utils/request'

// 查询点位列表
export function listPilePoint(query) {
  return request({
    url: '/device/point/list',
    method: 'get',
    params: query
  })
}

// 根据基桩ID获取每个orderNum的最新点位数据
export function listLatestPilePointByPileId(pileId) {
  return request({
    url: '/device/point/listLatestByPileId',
    method: 'get',
    params: { pileId }
  })
}

// 查询点位详细
export function getPilePoint(pointId) {
  return request({
    url: '/device/point/' + pointId,
    method: 'get'
  })
}

// 新增点位
export function addPilePoint(data) {
  return request({
    url: '/device/point',
    method: 'post',
    data: data
  })
}

// 修改点位
export function updatePilePoint(data) {
  return request({
    url: '/device/point',
    method: 'put',
    data: data
  })
}

// 删除点位
export function delPilePoint(pointId) {
  return request({
    url: '/device/point/' + pointId,
    method: 'delete'
  })
} 