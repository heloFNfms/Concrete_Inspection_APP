import { getToken } from '@/utils/auth'

// WebSocket连接状态常量
export const WebSocketState = {
  CONNECTING: 0,  // 连接中
  OPEN: 1,        // 已连接
  CLOSING: 2,     // 关闭中
  CLOSED: 3       // 已关闭
}

/**
 * 创建设备数据WebSocket连接
 * 
 * @param {Number} deviceId 设备ID
 * @param {Function} onMessage 消息处理回调函数
 * @param {Function} onOpen 连接打开回调函数
 * @param {Function} onClose 连接关闭回调函数
 * @param {Function} onError 连接错误回调函数
 * @returns {WebSocket} WebSocket实例
 */
export function createDeviceWebSocket(deviceId, onMessage, onOpen, onClose, onError) {
  // 确定WebSocket连接地址
  const protocol = window.location.protocol === 'https:' ? 'wss://' : 'ws://'
  // 直接使用当前主机地址，不依赖process.env
  const baseUrl = window.location.host
  // 修正WebSocket URL格式，确保路径正确
  const wsUrl = `${protocol}${baseUrl}/websocket/device?deviceId=${deviceId}&token=${getToken()}`
  
  console.log('创建WebSocket连接:', wsUrl);
  
  const ws = new WebSocket(wsUrl)
  
  // 连接打开处理
  ws.onopen = function(event) {
    console.log('WebSocket连接已建立')
    if (typeof onOpen === 'function') {
      onOpen(event)
    }
  }
  
  // 消息处理
  ws.onmessage = function(event) {
    if (typeof onMessage === 'function') {
      try {
        const data = JSON.parse(event.data)
        onMessage(data)
      } catch (e) {
        console.error('解析WebSocket消息失败:', e)
        onMessage(event.data)
      }
    }
  }
  
  // 连接关闭处理
  ws.onclose = function(event) {
    console.log('WebSocket连接已关闭:', event.code, event.reason)
    if (typeof onClose === 'function') {
      onClose(event)
    }
  }
  
  // 连接错误处理
  ws.onerror = function(event) {
    console.error('WebSocket连接发生错误:', event)
    if (typeof onError === 'function') {
      onError(event)
    }
  }
  
  return ws
}

/**
 * 向WebSocket服务器发送消息
 * 
 * @param {WebSocket} ws WebSocket实例
 * @param {String} action 操作类型
 * @param {Object} data 消息数据
 */
export function sendWebSocketMessage(ws, action, data = {}) {
  if (ws && ws.readyState === WebSocketState.OPEN) {
    const message = {
      action,
      ...data
    }
    ws.send(JSON.stringify(message))
  } else {
    console.error('WebSocket未连接，无法发送消息')
  }
}

/**
 * 订阅设备数据
 * 
 * @param {WebSocket} ws WebSocket实例
 * @param {Number} deviceId 设备ID
 */
export function subscribeDeviceData(ws, deviceId) {
  sendWebSocketMessage(ws, 'subscribe', { deviceId })
}

/**
 * 取消订阅设备数据
 * 
 * @param {WebSocket} ws WebSocket实例
 * @param {Number} deviceId 设备ID
 */
export function unsubscribeDeviceData(ws, deviceId) {
  sendWebSocketMessage(ws, 'unsubscribe', { deviceId })
}

/**
 * 请求设备数据
 * 
 * @param {WebSocket} ws WebSocket实例
 * @param {Number} deviceId 设备ID
 */
export function requestDeviceData(ws, deviceId) {
  sendWebSocketMessage(ws, 'getDevice', { deviceId })
}

/**
 * 处理WebSocket接收到的数据
 * 
 * @param {Object} data 接收到的数据
 * @param {Function} callback 回调函数
 */
export function processWebSocketData(data, callback) {
  if (!data) return;
  
  // 处理设备数据
  if (data.device) {
    // 确保设备数据完整
    if (!data.device.oilLevel) {
      data.device.oilLevel = 0;
    }
  }
  
  // 处理基桩数据
  if (data.piles && Array.isArray(data.piles)) {
    data.piles.forEach(pileData => {
      // 确保基桩数据中包含室内环境数据
      if (pileData.pile) {
        if (!pileData.pile.indoorTemp) pileData.pile.indoorTemp = 0;
        if (!pileData.pile.indoorHumidity) pileData.pile.indoorHumidity = 0;
        if (!pileData.pile.coLevel) pileData.pile.coLevel = 0;
        
        // 处理点位数据
        if (pileData.points && Array.isArray(pileData.points)) {
          pileData.points.forEach(pointData => {
            if (pointData.point && !pointData.point.concreteTemp) {
              pointData.point.concreteTemp = 0;
            }
          });
        }
      }
    });
  }
  
  // 处理报警数据
  if (!data.alarms) {
    data.alarms = [];
  }
  
  if (typeof callback === 'function') {
    callback(data);
  }
  
  return data;
}

/**
 * 关闭WebSocket连接
 * 
 * @param {WebSocket} ws WebSocket实例
 */
export function closeWebSocket(ws) {
  if (ws) {
    ws.close();
  }
} 