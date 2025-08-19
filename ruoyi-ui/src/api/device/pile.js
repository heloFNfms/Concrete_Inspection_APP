import request from '@/utils/request'

// 查询基桩列表
export function listPile(query) {
  return request({
    url: '/device/pile/list',
    method: 'get',
    params: query
  })
}

// 查询基桩详细
export function getPile(pileId) {
  return request({
    url: '/device/pile/' + pileId,
    method: 'get'
  })
}

// 新增基桩
export function addPile(data) {
  return request({
    url: '/device/pile',
    method: 'post',
    data: data
  })
}

// 修改基桩
export function updatePile(data) {
  return request({
    url: '/device/pile',
    method: 'put',
    data: data
  })
}

// 删除基桩
export function delPile(pileId) {
  return request({
    url: '/device/pile/' + pileId,
    method: 'delete'
  })
}

// 获取基桩室内环境历史数据
export function getPileIndoorHistory(pileId) {
  return request({
    url: '/device/pile/indoor/history/' + pileId,
    method: 'get'
  })
} 