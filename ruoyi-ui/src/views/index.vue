<template>
  <div class="app-container device-monitor">
    <!-- 顶部统计信息区域 -->
    <div class="data-header">
      <div class="header-left">
        <div class="title">基桩监控管理平台</div>
        <div class="time">{{ currentDateTime }}</div>
      </div>
      <div class="header-center">
        <div id="device-status-chart" style="width: 100%; height: 100px;"></div>
      </div>
      <div class="header-right">
        <el-select v-model="selectedDeviceId" placeholder="选择设备" @change="handleDeviceChange" :loading="loading.devices">
          <el-option
            v-for="item in deviceOptions"
            :key="item.deviceId"
            :label="item.deviceName"
            :value="item.deviceId">
            <span>{{ item.deviceName }}</span>
            <el-tag size="small" :type="item.status === '0' ? 'success' : (item.status === '1' ? 'danger' : 'info')" style="margin-left: 10px">
              {{ item.status === '0' ? '正常' : (item.status === '1' ? '故障' : '离线') }}
            </el-tag>
          </el-option>
        </el-select>
      </div>
    </div>

    <!-- 全局加载状态 -->
    <div v-if="loading.page" class="loading-container">
      <el-icon class="is-loading"><Loading /></el-icon>
      <p>加载中，请稍候...</p>
    </div>

    <!-- 错误提示 -->
    <div v-if="error" class="error-container">
      <el-alert
        title="数据加载失败"
        type="error"
        :description="error"
        show-icon
        :closable="false">
        <template #default>
          <div class="error-actions">
            <el-button type="primary" size="small" @click="retryLoading">重试</el-button>
          </div>
        </template>
      </el-alert>
    </div>

    <!-- 地图与数据展示区域 -->
    <div class="device-content" :style="{ display: loading.page || error ? 'none' : 'flex' }">
      <!-- 左侧面板 - 显示设备和基桩信息 -->
      <div class="left-panel">
        <div class="panel-title">设备信息</div>
        <div class="device-info-panel" v-if="currentDevice">
          <el-descriptions :column="1" border>
            <el-descriptions-item label="设备名称">{{ currentDevice.deviceName }}</el-descriptions-item>
            <el-descriptions-item label="设备编号">{{ currentDevice.deviceCode }}</el-descriptions-item>
            <el-descriptions-item label="所属分组">{{ currentDevice.groupName }}</el-descriptions-item>
            <el-descriptions-item label="状态">
              <el-tag :type="currentDevice.status === '0' ? 'success' : (currentDevice.status === '1' ? 'danger' : 'info')">
                {{ currentDevice.status === '0' ? '正常' : (currentDevice.status === '1' ? '故障' : '离线') }}
              </el-tag>
            </el-descriptions-item>
            <el-descriptions-item label="创建时间">{{ formatTime(currentDevice.createTime) }}</el-descriptions-item>
          </el-descriptions>
        </div>
        
        <div class="panel-title">基桩列表</div>
        <div class="pile-list">
          <div 
            v-for="(pile, index) in piles" 
            :key="pile.pileId" 
            class="pile-item" 
            :class="{ 'active': selectedPileId === pile.pileId }"
            @click="handlePileClick(pile)">
            <div class="pile-status" :class="pile.status === '0' ? 'status-normal' : 'status-fault'"></div>
            <div class="pile-info">
              <div class="pile-name">{{ pile.pileName || `基桩${pile.orderNum || index + 1}` }}</div>
              <div class="pile-code">编号: {{ pile.pileCode || pile.pileId }}</div>
            </div>
            <el-badge :value="getPointsCount(pile)" class="pile-badge" />
          </div>
        </div>

        <div class="panel-title">基桩环境</div>
        <div class="environment-info" v-if="selectedPile">
          <div class="env-item">
            <div class="env-label">室内温度</div>
            <div class="env-value">{{ selectedPile.indoorTemp || 0 }}℃</div>
          </div>
          <div class="env-item">
            <div class="env-label">室内湿度</div>
            <div class="env-value">{{ selectedPile.indoorHumidity || 0 }}%</div>
          </div>
          <div class="env-item">
            <div class="env-label">CO浓度</div>
            <div class="env-value">{{ selectedPile.coLevel || 0 }}ppm</div>
          </div>
        </div>
      </div>
      
      <!-- 中间区域 -->
      <div class="center-panel">
        <!-- 地图区域 -->
        <div class="map-container">
          <div id="amap-container" class="amap-container"></div>
        </div>
        
        <!-- 报警信息区域 -->
        <div class="alarm-container">
          <div class="panel-title">
            报警信息
            <el-badge :value="alarms.length" :hidden="alarms.length === 0" class="alarm-badge" />
          </div>
          <div class="alarm-list" v-if="alarms.length > 0">
            <div 
              v-for="alarm in alarms" 
              :key="alarm.alarmId" 
              class="alarm-item"
              :class="{'alarm-unconfirmed': alarm.status === '0', 'alarm-urgent': alarm.alarmLevel === '2'}">
              <div class="alarm-header">
                <div class="alarm-type">
                  <el-tag :type="getAlarmTypeTag(alarm)" size="small">
                    {{ getAlarmTypeText(alarm) }}
                  </el-tag>
                </div>
                <div class="alarm-time">{{ formatTime(alarm.alarmTime) }}</div>
              </div>
              <div class="alarm-content">{{ alarm.alarmContent }}</div>
              <div class="alarm-footer">
                <div class="alarm-source">
                  {{ alarm.sourceType === '0' ? '设备' : '基桩' }}ID: {{ alarm.sourceId }}
                </div>
                <el-button 
                  v-if="alarm.status === '0'" 
                  type="primary" 
                  size="small" 
                  @click.stop="confirmAlarm(alarm.alarmId)">
                  确认
                </el-button>
              </div>
            </div>
          </div>
          <div v-else class="no-alarm">
            <i class="el-icon-bell"></i>
            <p>暂无报警信息</p>
          </div>
        </div>
      </div>
      
      <!-- 右侧面板 - 显示点位数据 -->
      <div class="right-panel">
        <div class="panel-title">点位信息</div>
        <div class="point-list" v-if="selectedPile">
          <el-table 
            :data="points" 
            height="300" 
            style="width: 100%" 
            :header-cell-style="{ background: '#1a2434', color: '#67cfff', fontSize: '14px' }"
            @row-click="handlePointClick">
            <el-table-column prop="pointId" label="点位ID" width="80"></el-table-column>
            <el-table-column prop="orderNum" label="序号" width="60"></el-table-column>
            <el-table-column prop="concreteTemp" label="混凝土温度(℃)"></el-table-column>
            <el-table-column prop="batteryLevel" label="电量(%)"></el-table-column>
            <el-table-column label="状态" width="80">
              <template #default="scope">
                <el-tag :type="scope.row.status === '0' ? 'success' : 'danger'" size="small">
                  {{ scope.row.status === '0' ? '正常' : '异常' }}
                </el-tag>
              </template>
            </el-table-column>
          </el-table>
        </div>

        <!-- 使用标签卡整合温度趋势和点位详情 -->
        <div class="chart-container" v-if="selectedPile">
          <el-tabs v-model="activeTab" type="card" class="custom-tabs">
            <el-tab-pane label="温度趋势" name="temperature">
              <div id="temperatureChart" class="chart"></div>
            </el-tab-pane>
            <el-tab-pane label="点位详情" name="pointDetail" v-if="selectedPoint">
              <div class="point-detail">
                <div class="detail-item">
                  <div class="detail-label">点位ID</div>
                  <div class="detail-value">{{ selectedPoint.point?.pointId }}</div>
                </div>
                <div class="detail-item">
                  <div class="detail-label">插入顺序</div>
                  <div class="detail-value">{{ selectedPoint.point?.orderNum || '未知' }}</div>
                </div>
                <div class="detail-item">
                  <div class="detail-label">混凝土温度</div>
                  <div class="detail-value">{{ selectedPoint.point?.concreteTemp || 0 }}℃</div>
                </div>
                <div class="detail-item">
                  <div class="detail-label">电池电量</div>
                  <div class="detail-value">{{ selectedPoint.point?.batteryLevel || 0 }}%</div>
                </div>
                <div class="detail-item">
                  <div class="detail-label">状态</div>
                  <div class="detail-value">
                    <el-tag :type="selectedPoint.point?.status === '0' ? 'success' : 'danger'" size="small">
                      {{ selectedPoint.point?.status === '0' ? '正常' : '异常' }}
                    </el-tag>
                  </div>
                </div>
                <div class="detail-item">
                  <div class="detail-label">更新时间</div>
                  <div class="detail-value">{{ formatTime(selectedPoint.point?.createTime) }}</div>
                </div>
              </div>
            </el-tab-pane>
          </el-tabs>
        </div>

        <!-- 视频监控部分 -->
        <div class="video-container">
          <div class="panel-title">视频监控</div>
          <div class="video-content">
            <div v-if="selectedPile" class="video-player">
              <div class="video-placeholder">
                <i class="el-icon-video-camera"></i>
                <p>{{ selectedPile.pileName || `基桩${selectedPile.orderNum}` }} 监控画面</p>
              </div>
              <div class="video-controls">
                <el-button size="small" icon="el-icon-video-play" circle></el-button>
                <el-button size="small" icon="el-icon-refresh" circle></el-button>
                <el-button size="small" icon="el-icon-full-screen" circle></el-button>
              </div>
            </div>
            <div v-else class="no-video">
              <i class="el-icon-video-camera"></i>
              <p>请选择基桩查看监控画面</p>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup name="Index">
import { ref, reactive, onMounted, onUnmounted, computed, watch, nextTick } from 'vue';
import { parseTime } from '@/utils/ruoyi'; 
import * as echarts from 'echarts';
import AMapLoader from '@amap/amap-jsapi-loader';
import { Pie } from '@antv/g2plot';
import { listDevice } from "@/api/device/device";
import { getDeviceFullData, getLatestPilePoints } from "@/api/device/deviceData";
import { 
  createDeviceWebSocket, 
  requestDeviceData, 
  closeWebSocket, 
  processWebSocketData,
  WebSocketState,
  subscribeDeviceData,
  unsubscribeDeviceData
} from "@/api/device/webSocket";
import { getAlarmByDeviceId, confirmAlarm as confirmAlarmApi } from "@/api/device/alarm";
import { ElMessage } from 'element-plus';
import { Loading } from '@element-plus/icons-vue';
import 'animate.css';

// 定义响应式数据
const statistics = reactive({
  deviceCount: 0,
  pileCount: 0,
  pointCount: 0,
  normalCount: 0,
  faultCount: 0,
  alarmCount: 0 // 新增报警数量统计
});

// 加载状态
const loading = reactive({
  page: true,
  devices: false,
  deviceData: false,
  map: false
});

// 错误状态
const error = ref('');

const currentDateTime = ref('');
const selectedDeviceId = ref(null);
const deviceOptions = ref([]);
const currentDevice = ref(null);
const piles = ref([]);
const selectedPileId = ref(null);
const selectedPile = ref(null);
const points = ref([]);
const selectedPoint = ref(null);
const ws = ref(null);
const map = ref(null);
const markers = ref([]);
const infoWindow = ref(null);
const fullData = ref({});
const AMapInstance = ref(null);
const temperatureChart = ref(null);
const alarms = ref([]); // 报警数据列表
const activeTab = ref('temperature');

// 格式化时间
function formatTime(time) {
  if (!time) return '';
  return parseTime(time);
}

// 获取指定基桩下的点位数量
function getPointsCount(pile) {
  if (!fullData.value || !fullData.value.piles) return 0;
  // Always return 6 for the point count based on requirements
  return 6;
}

// 获取报警类型标签样式
function getAlarmTypeTag(alarm) {
  if (alarm.alarmLevel === '2') return 'danger';
  if (alarm.alarmLevel === '1') return 'warning';
  return 'info';
}

// 获取报警类型文本
function getAlarmTypeText(alarm) {
  if (alarm.alarmType === '0') return '设备报警';
  if (alarm.alarmType === '1') return '基桩报警';
  return '系统报警';
}

// 确认报警
async function confirmAlarm(alarmId) {
  try {
    await confirmAlarmApi(alarmId);
    ElMessage.success('报警确认成功');
    
    // 更新本地报警列表状态
    const index = alarms.value.findIndex(item => item.alarmId === alarmId);
    if (index !== -1) {
      alarms.value[index].status = '1';
      alarms.value[index].confirmTime = new Date();
      alarms.value[index].confirmBy = 'admin'; // 实际应该从用户信息中获取
    }
    
    // 更新统计数据
    if (statistics.alarmCount > 0) {
      statistics.alarmCount--;
    }
  } catch (error) {
    console.error('确认报警失败:', error);
    ElMessage.error(`确认报警失败: ${error.message || '未知错误'}`);
  }
}

// 获取设备报警数据
async function fetchAlarmData(deviceId) {
  try {
    const response = await getAlarmByDeviceId(deviceId);
    if (response && response.rows) {
      alarms.value = response.rows;
      
      // 更新统计数据中的报警数量
      statistics.alarmCount = alarms.value.filter(alarm => alarm.status === '0').length;
    } else {
      alarms.value = [];
      statistics.alarmCount = 0;
    }
  } catch (error) {
    console.error('获取报警数据失败:', error);
    alarms.value = [];
  }
}

// 定时更新当前时间
const updateDateTime = () => {
  const now = new Date();
  currentDateTime.value = parseTime(now, '{y}-{m}-{d} {h}:{i}:{s}');
};

// 初始化高德地图
const initMap = async (retryCount = 0) => {
  try {
    console.log(`开始初始化地图...(尝试${retryCount + 1}次)`);
    loading.map = true;
    
    // 确保地图容器已经渲染
    await nextTick();
    
    // 尝试通过ID直接获取DOM元素
    const mapContainer = document.getElementById('amap-container');
    if (!mapContainer) {
      console.error('地图容器元素不存在，请检查DOM结构');
      throw new Error('地图容器元素不存在，请检查DOM结构');
    }
    
    console.log('找到地图容器');
    
    // 检查容器尺寸
    const width = mapContainer.offsetWidth;
    const height = mapContainer.offsetHeight;
    console.log('地图容器元素尺寸:', width, 'x', height);
    
    if (width === 0 || height === 0) {
      console.warn('地图容器尺寸为0，设置默认尺寸');
      // 设置容器样式确保有足够的空间
      mapContainer.style.width = '100%';
      mapContainer.style.height = '100%';
      mapContainer.style.minHeight = '300px'; // 减小最小高度，适应新布局
      mapContainer.style.position = 'relative';
      mapContainer.style.visibility = 'visible';
      
      // 等待样式应用
      await new Promise(resolve => setTimeout(resolve, 200));
      
      console.log('设置尺寸后:', mapContainer.offsetWidth, 'x', mapContainer.offsetHeight);
    }
    
    // 加载AMap
    AMapInstance.value = await AMapLoader.load({
      key: 'bb13f1b0d462f43c7d0af737302434af',
      version: '2.0',
      plugins: [] // 不在这里加载插件，而是通过plugin方法加载
    });
    
    console.log('AMap加载成功，创建地图实例...');
    
    // 创建地图实例 - 使用DOM ID
    map.value = new AMapInstance.value.Map('amap-container', {
      zoom: 11,
      center: [116.397428, 39.90923],  // 使用北京默认中心点
      viewMode: '2D',  // 改为2D模式，更稳定
      mapStyle: 'amap://styles/normal',
      resizeEnable: true // 启用自动调整大小
    });
    
    console.log('地图实例创建成功');
    
    loading.map = false;
    
    // 等待地图加载完成
    await new Promise(resolve => {
      map.value.on('complete', () => {
        console.log('地图加载完成事件触发');
        resolve();
      });
      
      // 如果地图已经完成加载，直接解析
      if (map.value.getStatus().complete) {
        console.log('地图已完成加载');
        resolve();
      }
      
      // 超时处理
      setTimeout(resolve, 2000);
    });
    
    // 添加卫星图层
    try {
      const satellite = new AMapInstance.value.TileLayer.Satellite();
      const roadNet = new AMapInstance.value.TileLayer.RoadNet();
      map.value.add([satellite, roadNet]);
      console.log('添加卫星图层成功');
    } catch (e) {
      console.warn('添加卫星图层失败:', e);
    }
    
    // 使用plugin方法加载控件
    try {
      AMapInstance.value.plugin(['AMap.ToolBar'], function() {
        // 异步加载插件
        const toolbar = new AMapInstance.value.ToolBar({
          position: 'RT'
        });
        map.value.addControl(toolbar);
      console.log('添加工具栏控件成功');
      });
    } catch (e) {
      console.warn('添加工具栏控件失败:', e);
    }
    
    try {
      AMapInstance.value.plugin(['AMap.Scale'], function() {
        // 异步加载插件
        const scale = new AMapInstance.value.Scale();
        map.value.addControl(scale);
      console.log('添加比例尺控件成功');
      });
    } catch (e) {
      console.warn('添加比例尺控件失败:', e);
    }
    
    // 创建信息窗体
    try {
      infoWindow.value = new AMapInstance.value.InfoWindow({
        isCustom: true,
        offset: new AMapInstance.value.Pixel(0, -30),
        autoMove: true
      });
      console.log('创建信息窗体成功');
    } catch (e) {
      console.warn('创建信息窗体失败:', e);
    }
    
    // 监听窗口大小变化，重新调整地图大小
    window.addEventListener('resize', () => {
      if (map.value) {
        map.value.resize();
      }
    });

    return AMapInstance.value;
  } catch (e) {
    console.error('地图加载失败', e);
    loading.map = false;
    
    // 如果失败次数小于3次，则尝试重新初始化
    if (retryCount < 3) {
      console.log(`地图初始化失败，${retryCount + 1}秒后重试...`);
      return new Promise((resolve) => {
        setTimeout(async () => {
          try {
            const result = await initMap(retryCount + 1);
            resolve(result);
          } catch (retryError) {
            resolve(null);
          }
        }, (retryCount + 1) * 1000);
      });
    }
    
    throw e;
  }
};

// 更新地图标记点
const updateMapMarkers = () => {
  try {
    // 如果地图未初始化或数据为空，直接返回
    if (!map.value || !fullData.value || !fullData.value.device || !AMapInstance.value) {
      console.warn('地图或数据未准备好，无法更新标记');
      return;
    }

    console.log('开始更新地图标记点');

    // 清除旧标记
    if (markers.value.length) {
      try {
        markers.value.forEach(marker => {
          map.value.remove(marker);
        });
        markers.value = [];
      } catch (e) {
        console.warn('清除旧标记失败:', e);
      }
    }

    // 设备标记 - 显示设备位置
    if (fullData.value.device) {
      const device = fullData.value.device;
      let devicePosition;
      
      // 如果设备有位置信息，则使用实际位置
      if (device.longitude && device.latitude) {
        const lng = parseFloat(device.longitude);
        const lat = parseFloat(device.latitude);
        
        // 验证经纬度是否有效
        if (!isNaN(lng) && !isNaN(lat) && 
            lng >= -180 && lng <= 180 && 
            lat >= -90 && lat <= 90) {
          devicePosition = [lng, lat];
          console.log('设备位置有效:', devicePosition);
          
          try {
            const deviceIcon = new AMapInstance.value.Icon({
              size: new AMapInstance.value.Size(40, 40),
              image: '/assets/images/device-icon.svg',
              imageSize: new AMapInstance.value.Size(40, 40)
            });
            
            const deviceMarker = new AMapInstance.value.Marker({
              position: devicePosition,
              icon: deviceIcon,
              offset: new AMapInstance.value.Pixel(-20, -20),
              title: device.deviceName,
              zIndex: 110
            });
            
            deviceMarker.on('click', () => {
              try {
                const content = `
                  <div class="map-info-window device-info">
                    <div class="info-title">${device.deviceName}</div>
                    <div class="info-content">
                      <p>设备编号: ${device.deviceCode || "未知"}</p>
                      <p>状态: ${device.status === '0' ? '正常' : (device.status === '1' ? '故障' : '离线')}</p>
                      <p>基桩数量: ${fullData.value.piles ? fullData.value.piles.length : 0}</p>
                      <p>报警数量: ${fullData.value.alarms ? fullData.value.alarms.length : 0}</p>
                    </div>
                  </div>
                `;
                infoWindow.value.setContent(content);
                infoWindow.value.open(map.value, devicePosition);
              } catch (e) {
                console.warn('打开设备信息窗体失败:', e);
              }
            });
            
            map.value.add(deviceMarker);
            markers.value.push(deviceMarker);
            
            // 设置地图中心为设备位置
            map.value.setCenter(devicePosition);
          } catch (e) {
            console.warn('创建设备标记失败:', e);
          }
        } else {
          console.warn('设备经纬度无效:', device.longitude, device.latitude);
        }
      } else {
        console.warn('设备没有位置信息');
      }
    }
    
    // 基桩标记 - 显示所有基桩位置
    if (fullData.value.piles && fullData.value.piles.length) {
      console.log(`开始处理${fullData.value.piles.length}个基桩标记`);
      
      // 获取有效的地图中心点作为默认位置
      let defaultCenter;
      try {
        const center = map.value.getCenter();
        if (center && !isNaN(center.lng) && !isNaN(center.lat)) {
          defaultCenter = [center.lng, center.lat];
        } else {
          defaultCenter = [116.397428, 39.90923]; // 北京默认中心
        }
      } catch (e) {
        console.warn('获取地图中心点失败，使用默认值:', e);
        defaultCenter = [116.397428, 39.90923]; // 北京默认中心
      }
      
      // 获取有效的设备位置作为基准点
      let deviceBasePosition = defaultCenter;
      if (fullData.value.device && 
          fullData.value.device.longitude && 
          fullData.value.device.latitude) {
        const devLng = parseFloat(fullData.value.device.longitude);
        const devLat = parseFloat(fullData.value.device.latitude);
        
        if (!isNaN(devLng) && !isNaN(devLat) && 
            devLng >= -180 && devLng <= 180 && 
            devLat >= -90 && devLat <= 90) {
          deviceBasePosition = [devLng, devLat];
        }
      }
      
      fullData.value.piles.forEach((pileData, index) => {
        try {
          const pile = pileData.pile;
          if (!pile) {
            console.warn(`基桩数据不完整，跳过索引 ${index}`);
            return;
          }
          
          // 使用实际经纬度位置，如果没有则使用默认逻辑
          let position;
          if (pile.longitude && pile.latitude) {
            const lng = parseFloat(pile.longitude);
            const lat = parseFloat(pile.latitude);
            
            // 验证经纬度是否有效
            if (!isNaN(lng) && !isNaN(lat) && 
                lng >= -180 && lng <= 180 && 
                lat >= -90 && lat <= 90) {
              position = [lng, lat];
            } else {
              console.warn(`基桩 ${pile.pileId} 经纬度无效:`, pile.longitude, pile.latitude);
              // 使用基于设备位置的偏移
              const radius = 0.001; // 约100米
              const angle = index * (Math.PI * 2 / fullData.value.piles.length);
              const offsetX = Math.cos(angle) * radius;
              const offsetY = Math.sin(angle) * radius;
              
              position = [deviceBasePosition[0] + offsetX, deviceBasePosition[1] + offsetY];
            }
          } else {
            // 没有经纬度，使用基于设备位置的偏移
            const radius = 0.001; // 约100米
            const angle = index * (Math.PI * 2 / fullData.value.piles.length);
            const offsetX = Math.cos(angle) * radius;
            const offsetY = Math.sin(angle) * radius;
            
            position = [deviceBasePosition[0] + offsetX, deviceBasePosition[1] + offsetY];
          }
          
          // 为基桩创建自定义图标
          const normalSvg = `
            <svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32">
              <circle cx="16" cy="16" r="14" fill="#1a2434" stroke="#67c23a" stroke-width="2"/>
              <text x="16" y="20" fill="#67c23a" font-size="12" text-anchor="middle">${pile.orderNum || index + 1}</text>
            </svg>
          `;
          
          const faultSvg = `
            <svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32">
              <circle cx="16" cy="16" r="14" fill="#1a2434" stroke="#f56c6c" stroke-width="2"/>
              <text x="16" y="20" fill="#f56c6c" font-size="12" text-anchor="middle">${pile.orderNum || index + 1}</text>
            </svg>
          `;
          
          // 将SVG字符串转换为Base64
          const svgToBase64 = (svgStr) => {
            try {
              return 'data:image/svg+xml;base64,' + btoa(unescape(encodeURIComponent(svgStr)));
            } catch (e) {
              console.warn('SVG转Base64失败:', e);
              return '';
            }
          };
          
          const icon = new AMapInstance.value.Icon({
            size: new AMapInstance.value.Size(32, 32),
            image: pile.status === '0' ? svgToBase64(normalSvg) : svgToBase64(faultSvg),
            imageSize: new AMapInstance.value.Size(32, 32)
          });
          
          const marker = new AMapInstance.value.Marker({
            position: position,
            icon: icon,
            offset: new AMapInstance.value.Pixel(-16, -16),
            title: pile.pileName || `基桩${pile.orderNum || index + 1}`,
            zIndex: 100
          });
          
          marker.on('click', () => {
            try {
              selectedPileId.value = pile.pileId;
              handlePileClick(pile);
              
              const pointsCount = pileData.points ? pileData.points.length : 0;
              const content = `
                <div class="map-info-window pile-info">
                  <div class="info-title">${pile.pileName || `基桩${pile.orderNum || index + 1}`}</div>
                  <div class="info-content">
                    <p>基桩编号: ${pile.pileCode || "未知"}</p>
                    <p>状态: ${pile.status === '0' ? '<span style="color:#67c23a">正常</span>' : '<span style="color:#f56c6c">异常</span>'}</p>
                    <p>室内温度: ${pile.indoorTemp || 0}℃</p>
                    <p>室内湿度: ${pile.indoorHumidity || 0}%</p>
                    <p>CO浓度: ${pile.coLevel || 0}ppm</p>
                    <p>点位数量: ${pointsCount}</p>
                  </div>
                </div>
              `;
              infoWindow.value.setContent(content);
              infoWindow.value.open(map.value, position);
            } catch (e) {
              console.warn('打开基桩信息窗体失败:', e);
            }
          });
          
          map.value.add(marker);
          markers.value.push(marker);
          
          // 为每个基桩添加点位标记
          if (pileData.points && pileData.points.length) {
            pileData.points.forEach((pointData, pointIndex) => {
              try {
                const point = pointData.point;
                if (!point) {
                  console.warn(`点位数据不完整，跳过基桩 ${pile.pileId} 的点位索引 ${pointIndex}`);
                  return;
                }
                
                // 围绕基桩分布点位
                const pointRadius = 0.0002; // 约20米
                const pointAngle = pointIndex * (Math.PI * 2 / pileData.points.length);
                const pointOffsetX = Math.cos(pointAngle) * pointRadius;
                const pointOffsetY = Math.sin(pointAngle) * pointRadius;
                
                const pointPosition = [position[0] + pointOffsetX, position[1] + pointOffsetY];
                
                // 为点位创建自定义图标
                const pointSvg = `
                  <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 16 16">
                    <circle cx="8" cy="8" r="7" fill="${point.status === '0' ? '#67c23a' : '#f56c6c'}" opacity="0.7"/>
                    <circle cx="8" cy="8" r="3" fill="#fff"/>
                  </svg>
                `;
                
                const pointIcon = new AMapInstance.value.Icon({
                  size: new AMapInstance.value.Size(16, 16),
                  image: svgToBase64(pointSvg),
                  imageSize: new AMapInstance.value.Size(16, 16)
                });
                
                const pointMarker = new AMapInstance.value.Marker({
                  position: pointPosition,
                  icon: pointIcon,
                  offset: new AMapInstance.value.Pixel(-8, -8),
                  title: `点位${point.orderNum || pointIndex + 1}`,
                  zIndex: 90
                });
                
                pointMarker.on('click', () => {
                  try {
                    selectedPoint.value = pointData;
                    
                    const content = `
                      <div class="map-info-window point-info">
                        <div class="info-title">点位${point.orderNum || pointIndex + 1}</div>
                        <div class="info-content">
                          <p>混凝土温度: ${point.concreteTemp || 0}℃</p>
                          <p>电量: ${point.batteryLevel || 0}%</p>
                          <p>状态: ${point.status === '0' ? '<span style="color:#67c23a">正常</span>' : '<span style="color:#f56c6c">异常</span>'}</p>
                        </div>
                      </div>
                    `;
                    infoWindow.value.setContent(content);
                    infoWindow.value.open(map.value, pointPosition);
                  } catch (e) {
                    console.warn('打开点位信息窗体失败:', e);
                  }
                });
                
                map.value.add(pointMarker);
                markers.value.push(pointMarker);
              } catch (e) {
                console.warn(`处理基桩 ${pile.pileId} 的点位 ${pointIndex} 失败:`, e);
              }
            });
          }
        } catch (e) {
          console.warn(`处理基桩索引 ${index} 失败:`, e);
        }
      });
    }
    
    // 调整地图视野
    try {
      if (markers.value.length > 1) {
        map.value.setFitView(markers.value);
        console.log('设置地图视野包含所有标记');
      } else if (markers.value.length === 1) {
        // 如果只有一个标记，设置更合适的缩放级别
        map.value.setCenter(markers.value[0].getPosition());
        map.value.setZoom(15);
        console.log('设置地图中心为单个标记');
      } else {
        // 设置默认视图
        map.value.setCenter([116.397428, 39.90923]);
        map.value.setZoom(12);
        console.log('设置地图默认视图');
      }
    } catch (e) {
      console.warn('调整地图视野失败:', e);
      // 设置一个安全的默认视图
      try {
        map.value.setCenter([116.397428, 39.90923]);
        map.value.setZoom(12);
      } catch (e2) {
        console.error('设置默认视图也失败:', e2);
      }
    }
    
    console.log('地图标记点更新完成');
  } catch (e) {
    console.error('更新地图标记发生错误:', e);
  }
};

// 初始化油位图表
const initOilLevelChart = () => {
  const chartDom = document.getElementById('oilLevelChart');
  if (!chartDom) return;
  
  const chart = echarts.init(chartDom);
  const option = {
    title: {
      text: '油箱油位',
      textStyle: {
        color: '#67cfff',
        fontSize: 16,
        fontWeight: 'bold'
      }
    },
    tooltip: {
      formatter: '{b}: {c}%',
      backgroundColor: 'rgba(26, 36, 52, 0.9)',
      borderColor: '#2c3c53',
      textStyle: {
        color: '#fff'
      }
    },
    series: [
      {
        type: 'gauge',
        startAngle: 180,
        endAngle: 0,
        center: ['50%', '75%'],
        radius: '90%',
        min: 0,
        max: 100,
        splitNumber: 10,
        axisLine: {
          lineStyle: {
            width: 6,
            color: [
              [0.3, '#ff6e76'],
              [0.7, '#fddd60'],
              [1, '#37a2da']
            ]
          }
        },
        pointer: {
          icon: 'path://M12.8,0.7l12,40.1H0.7L12.8,0.7z',
          length: '12%',
          width: 20,
          offsetCenter: [0, '-60%'],
          itemStyle: {
            color: 'inherit'
          }
        },
        axisTick: {
          length: 12,
          lineStyle: {
            color: 'inherit',
            width: 2
          }
        },
        splitLine: {
          length: 20,
          lineStyle: {
            color: 'inherit',
            width: 5
          }
        },
        axisLabel: {
          color: '#67cfff',
          fontSize: 12,
          distance: -60,
          formatter: function(value) {
            if (value === 0 || value === 50 || value === 100) {
              return value + '%';
            }
            return '';
          }
        },
        title: {
          offsetCenter: [0, '-20%'],
          fontSize: 14,
          color: '#67cfff'
        },
        detail: {
          fontSize: 30,
          offsetCenter: [0, '0%'],
          valueAnimation: true,
          formatter: function(value) {
            return Math.round(value) + '%';
          },
          color: '#fff'
        },
        data: [
          {
            value: fullData.value?.device?.oilLevel || 0,
            name: '油位'
          }
        ]
      }
    ]
  };
  
  chart.setOption(option);
  return chart;
};

// 初始化设备状态饼图
const initStatusPieChart = () => {
  const chartDom = document.getElementById('statusPieChart');
  if (!chartDom) return;
  
  const chart = echarts.init(chartDom);
  const option = {
    title: {
      text: '设备状态分布',
      textStyle: {
        color: '#67cfff',
        fontSize: 16,
        fontWeight: 'bold'
      }
    },
    tooltip: {
      trigger: 'item',
      backgroundColor: 'rgba(26, 36, 52, 0.9)',
      borderColor: '#2c3c53',
      textStyle: {
        color: '#fff'
      }
    },
    legend: {
      top: '25%',
      left: 'center',
      textStyle: {
        color: '#fff',
        fontSize: 12
      }
    },
    series: [
      {
        name: '设备状态',
        type: 'pie',
        radius: ['40%', '70%'],
        center: ['50%', '60%'],
        avoidLabelOverlap: false,
        itemStyle: {
          borderRadius: 10,
          borderColor: '#1a2434',
          borderWidth: 2
        },
        label: {
          show: false,
          position: 'center',
          color: '#fff'
        },
        emphasis: {
          label: {
            show: true,
            fontSize: 16,
            fontWeight: 'bold',
            color: '#fff'
          }
        },
        labelLine: {
          show: false
        },
        data: [
          { value: statistics.onlineCount, name: '正常', itemStyle: { color: '#67c23a' } },
          { value: statistics.faultCount, name: '故障', itemStyle: { color: '#f56c6c' } },
          { value: statistics.offlineCount, name: '离线', itemStyle: { color: '#909399' } }
        ]
      }
    ]
  };
  
  chart.setOption(option);
  return chart;
};

// 更新图表数据
const updateCharts = () => {
  // 检查元素是否存在
  const oilLevelChartDom = document.getElementById('oilLevelChart');
  if (oilLevelChartDom) {
    const oilLevelChart = echarts.getInstanceByDom(oilLevelChartDom);
    if (oilLevelChart) {
      oilLevelChart.setOption({
        series: [
          {
            data: [
              {
                value: fullData.value?.device?.oilLevel || 0
              }
            ]
          }
        ]
      });
    }
  }
  
  // 检查元素是否存在
  const statusPieChartDom = document.getElementById('statusPieChart');
  if (statusPieChartDom) {
    const statusPieChart = echarts.getInstanceByDom(statusPieChartDom);
    if (statusPieChart) {
      statusPieChart.setOption({
        series: [
          {
            data: [
              { value: statistics.onlineCount, name: '正常', itemStyle: { color: '#67c23a' } },
              { value: statistics.faultCount, name: '故障', itemStyle: { color: '#f56c6c' } },
              { value: statistics.offlineCount, name: '离线', itemStyle: { color: '#909399' } }
            ]
          }
        ]
      });
    }
  }
};

// 获取设备数据
const fetchDevices = async () => {
  loading.devices = true;
  error.value = '';
  
  try {
    const response = await listDevice();
    deviceOptions.value = response.rows;
    
    // 计算统计数据
    statistics.deviceCount = response.total;
    
    // 简化统计逻辑，避免多次API调用导致超时
    statistics.pileCount = 0;
    statistics.pointCount = 0;
    statistics.normalCount = 0;
    statistics.faultCount = 0;
    statistics.alarmCount = 0; // 初始化报警数量
    
    // 如果没有选择设备，默认选第一个
    if (!selectedDeviceId.value && response.rows.length > 0) {
      selectedDeviceId.value = response.rows[0].deviceId;
      await handleDeviceChange(selectedDeviceId.value);
    }
    
    return response;
  } catch (error) {
    console.error('获取设备数据失败:', error);
    error.value = `获取设备数据失败: ${error.message || '未知错误'}`;
    ElMessage.error(`获取设备数据失败: ${error.message || '未知错误'}`);
    throw error;
  } finally {
    loading.devices = false;
  }
};

// 设备变更处理
const handleDeviceChange = async (deviceId) => {
  if (!deviceId) return;
  
  loading.deviceData = true;
  error.value = '';
  
  try {
    // 先关闭当前的WebSocket连接
    closeWebSocketConnection();
    
    // 使用REST API获取初始数据
    const response = await getDeviceFullData(deviceId);
    // 使用processWebSocketData处理数据，确保数据完整性
    fullData.value = processWebSocketData(response.data);
    currentDevice.value = fullData.value.device;
    
    // 处理基桩数据
    if (fullData.value.piles) {
      piles.value = fullData.value.piles.map(item => item.pile);
      
      // 更新统计数据
      updateStatistics();
      
      if (piles.value.length > 0) {
        // 选择第一个基桩，并获取其最新点位数据
        await handlePileClick(piles.value[0]);
      } else {
        selectedPileId.value = null;
        selectedPile.value = null;
        points.value = [];
        selectedPoint.value = null;
      }
    }
    
    // 获取设备报警数据
    await fetchAlarmData(deviceId);
    
    // 确保地图和AMap实例已加载完成再更新标记
    if (map.value && AMapInstance.value) {
      updateMapMarkers();
    }
    
    // 更新图表
    updateTemperatureChart();
    
    // 建立WebSocket连接，实时接收数据更新
    setupWebSocket();
    
    return response;
  } catch (error) {
    console.error('加载设备数据失败:', error);
    error.value = `加载设备数据失败: ${error.message || '未知错误'}`;
    ElMessage.error(`加载设备数据失败: ${error.message || '未知错误'}`);
    throw error;
  } finally {
    loading.deviceData = false;
  }
};

// 重试加载
const retryLoading = async () => {
  error.value = '';
  loading.page = true;
  
  try {
    await initPage();
  } catch (err) {
    console.error('重试加载失败:', err);
    error.value = `重试加载失败: ${err.message || '未知错误'}`;
  } finally {
    loading.page = false;
  }
};

// 初始化页面
const initPage = async () => {
  try {
    console.log('开始初始化页面...');
    
    // 获取设备数据
    try {
      await fetchDevices();
      console.log('设备数据获取成功');
    } catch (err) {
      console.error('获取设备数据失败:', err);
      // 即使设备数据获取失败，也继续尝试初始化其他组件
    }
    
    // 初始化地图
    try {
      await initMap();
      console.log('地图初始化成功');
    } catch (err) {
      console.error('地图初始化失败:', err);
      // 即使地图初始化失败，也继续尝试初始化其他组件
    }
    
    // 初始化图表
    try {
      await initTemperatureChart();
      console.log('温度图表初始化成功');
    } catch (err) {
      console.error('温度图表初始化失败:', err);
    }
    
    // 如果有设备数据，更新地图标记
    if (fullData.value && fullData.value.device && map.value && AMapInstance.value) {
      try {
        updateMapMarkers();
      } catch (err) {
        console.error('更新地图标记失败:', err);
      }
    } else {
      console.warn('缺少更新地图标记所需的数据或组件');
    }
    
    // 检查是否有任何关键组件初始化成功
    const hasDeviceData = deviceOptions.value && deviceOptions.value.length > 0;
    const hasMap = map.value !== null;
    const hasChart = temperatureChart.value !== null;
    
    if (!hasDeviceData && !hasMap && !hasChart) {
      // 所有关键组件都初始化失败
      throw new Error('所有关键组件初始化失败，请检查网络连接或刷新页面');
    }
    
    console.log('页面初始化完成');
    return true;
  } catch (err) {
    console.error('页面初始化失败:', err);
    error.value = `页面初始化失败: ${err.message || '未知错误'}`;
    return false;
  }
};

// 基桩点击处理
const handlePileClick = async (pile) => {
  try {
    // 如果已经选中这个基桩，避免重复处理
    if (selectedPileId.value === pile.pileId) {
      console.log(`已经选中基桩 ${pile.pileId}, 避免重复处理`);
      return;
    }
    
    console.log(`点击基桩: ${pile.pileId}, 开始获取最新点位数据...`);
    
    // 先清空点位数据，再更新选中的基桩
    points.value = [];
    selectedPoint.value = null;
    
    // 更新选中的基桩 - 将这步移到最后，以避免触发额外的watch更新
    const previousPileId = selectedPileId.value;
    selectedPileId.value = pile.pileId;
    selectedPile.value = pile;
    
    try {
      // 调用API获取该基桩下每个顺序的最新点位数据
      const response = await getLatestPilePoints(pile.pileId);
      if (response && response.rows) {
        console.log(`获取到 ${response.rows.length} 个点位数据`);
        points.value = response.rows;
        
        // 如果有点位数据，选中第一个
        if (response.rows.length > 0) {
          // 构造点位完整数据结构，与WebSocket数据格式保持一致
          selectedPoint.value = {
            point: response.rows[0]
          };
        }
        
        // 确保DOM元素已经更新
        await nextTick();
        
        // 使用setTimeout进一步确保DOM准备就绪
        setTimeout(() => {
          // 更新温度趋势图
          updateTemperatureChart();
        }, 100);
      } else {
        console.warn(`未获取到基桩 ${pile.pileId} 的点位数据`);
      }
    } catch (error) {
      console.error(`获取基桩 ${pile.pileId} 的点位数据失败:`, error);
      ElMessage.error(`获取点位数据失败: ${error.message || '未知错误'}`);
      
      // 如果发生错误，恢复之前的选择
      selectedPileId.value = previousPileId;
      if (previousPileId) {
        selectedPile.value = piles.value.find(p => p.pileId === previousPileId) || null;
      } else {
        selectedPile.value = null;
      }
    }
  } catch (error) {
    console.error(`处理基桩点击发生错误:`, error);
    ElMessage.error(`操作失败: ${error.message || '未知错误'}`);
  }
};

// 点位点击处理
const handlePointClick = (row) => {
  try {
    console.log('点击点位:', row);
    
    // 构造点位完整数据结构，与WebSocket数据格式保持一致
    selectedPoint.value = {
      point: row
    };
    
    // 自动切换到点位详情标签
    activeTab.value = 'pointDetail';
    
    console.log('已选中点位:', selectedPoint.value);
  } catch (error) {
    console.error('点位选择处理失败:', error);
  }
};

// 设置WebSocket连接
const setupWebSocket = () => {
  try {
    // 如果已有连接且连接是打开的，则不重复创建
    if (ws.value && ws.value.readyState === 1) {
      return;
    }
    
    const deviceId = fullData.value?.device?.deviceId;
    if (!deviceId) {
      console.warn("没有设备ID，无法建立WebSocket连接");
      return;
    }
    
    console.log("正在建立WebSocket连接，设备ID:", deviceId);
    
    // 创建WebSocket连接
    ws.value = createDeviceWebSocket(
      deviceId,
      handleWebSocketMessage,
      handleWebSocketOpen,
      handleWebSocketClose,
      handleWebSocketError
    );
    
    // 添加连接超时处理
    setTimeout(() => {
      if (ws.value && ws.value.readyState === 0) {
        console.warn("WebSocket连接超时，准备重试");
        ws.value.close();
        retryWebSocketConnection(deviceId);
      }
    }, 5000);
  } catch (error) {
    console.error("WebSocket连接创建失败:", error);
    // 尝试重新连接
    retryWebSocketConnection(fullData.value?.device?.deviceId);
  }
};

// 重试WebSocket连接
const retryWebSocketConnection = (deviceId, retryCount = 0) => {
  if (!deviceId || retryCount >= 3) {
    console.error("WebSocket连接重试失败或已达最大重试次数");
    return;
  }
  
  console.log(`WebSocket连接重试 (${retryCount + 1}/3)...`);
  
  // 延迟重试
  setTimeout(() => {
    try {
      ws.value = createDeviceWebSocket(
        deviceId,
        handleWebSocketMessage,
        handleWebSocketOpen,
        handleWebSocketClose,
        (error) => {
          handleWebSocketError(error);
          // 发生错误时继续重试
          retryWebSocketConnection(deviceId, retryCount + 1);
        }
      );
    } catch (error) {
      console.error("WebSocket重试连接失败:", error);
      // 继续重试
      retryWebSocketConnection(deviceId, retryCount + 1);
    }
  }, 2000 * (retryCount + 1)); // 逐渐增加重试间隔
};

// 处理WebSocket消息
const handleWebSocketMessage = (data) => {
  try {
    console.log("收到WebSocket消息:", data);
    // 使用processWebSocketData处理数据，确保数据完整性
    fullData.value = processWebSocketData(data);
    
    // 更新设备信息
    if (fullData.value.device) {
      currentDevice.value = fullData.value.device;
    }
    
    // 更新基桩信息
    if (fullData.value.piles && Array.isArray(fullData.value.piles)) {
      piles.value = fullData.value.piles.map(item => item.pile);
      
      // 更新统计数据
      updateStatistics();
      
      // 如果当前有选中的基桩，检查并更新
      if (selectedPileId.value) {
        const selectedPileExists = piles.value.some(p => p.pileId === selectedPileId.value);
        if (selectedPileExists) {
          handlePileClick(piles.value.find(p => p.pileId === selectedPileId.value));
        } else if (piles.value.length > 0) {
          selectedPileId.value = piles.value[0].pileId;
          handlePileClick(piles.value[0]);
        }
      }
    }
    
    // 处理报警数据
    if (fullData.value.alarms) {
      // 更新报警列表
      alarms.value = fullData.value.alarms;
      
      // 更新统计数据中的报警数量
      statistics.alarmCount = alarms.value.filter(alarm => alarm.status === '0').length;
      
      // 如果有新的未确认报警，播放提示音效或显示通知
      const newAlarms = alarms.value.filter(
        alarm => alarm.status === '0' && 
        new Date(alarm.alarmTime) > new Date(Date.now() - 30000)
      ); // 30秒内的新报警
      
      if (newAlarms.length > 0) {
        // 显示通知提示
        ElMessage({
          message: `收到${newAlarms.length}条新报警`,
          type: 'warning',
          duration: 3000
        });
      }
    }
    
    // 确保地图和AMap实例已加载完成再更新标记
    if (map.value && AMapInstance.value) {
      updateMapMarkers();
    }
    
    // 更新图表
    updateTemperatureChart();
  } catch (error) {
    console.error("处理WebSocket消息失败:", error);
  }
};

// 处理WebSocket连接打开
const handleWebSocketOpen = () => {
  console.log("WebSocket连接已建立");
  
  // 连接成功后，请求获取最新数据
  if (ws.value && ws.value.readyState === 1 && selectedDeviceId.value) {
    requestDeviceData(ws.value, selectedDeviceId.value);
  }
};

// 处理WebSocket连接关闭
const handleWebSocketClose = () => {
  console.log("WebSocket连接已关闭");
};

// 处理WebSocket连接错误
const handleWebSocketError = (error) => {
  console.error("WebSocket连接错误", error);
};

// 关闭WebSocket连接
const closeWebSocketConnection = () => {
  if (ws.value) {
    closeWebSocket(ws.value);
    ws.value = null;
  }
};

// 更新统计数据
const updateStatistics = () => {
  // 重置统计数据
  statistics.pileCount = 0;
  statistics.pointCount = 0;
  statistics.normalCount = 0;
  statistics.faultCount = 0;
  
  // 基桩数量
  if (piles.value) {
    statistics.pileCount = piles.value.length;
  }
  
  // 点位数量和状态统计
  if (fullData.value && fullData.value.piles) {
    let pointCount = 0;
    let normalCount = 0;
    let faultCount = 0;
    
    fullData.value.piles.forEach(pile => {
      if (pile.points && Array.isArray(pile.points)) {
        pointCount += pile.points.length;
        
        pile.points.forEach(pointData => {
          if (pointData.point && pointData.point.status === '0') {
            normalCount++;
          } else if (pointData.point) {
            faultCount++;
          }
        });
      }
    });
    
    statistics.pointCount = pointCount;
    statistics.normalCount = normalCount;
    statistics.faultCount = faultCount;
  }
};

// 初始化温度趋势图
const initTemperatureChart = async () => {
  try {
    // 等待DOM渲染完成
    await nextTick();
    
    const chartDom = document.getElementById('temperatureChart');
    if (!chartDom) {
      console.warn('Temperature chart container does not exist, skipping initialization');
      return null;
    }
    
    console.log('Initializing temperature trend chart...');
    
    // 先销毁旧实例
    if (temperatureChart.value) {
      temperatureChart.value.dispose(); // 确保销毁旧实例
      temperatureChart.value = null;
    }
    
    // 清理DOM内容
    chartDom.innerHTML = '';
    
    // 确保父容器具有高度，以使图表容器正常显示
    const chartContainer = chartDom.closest('.chart-container');
    if (chartContainer) {
      chartContainer.style.height = '250px';
    }
    
    // 明确设置容器尺寸
    chartDom.style.width = '100%';
    chartDom.style.height = '200px';
    chartDom.style.minHeight = '200px';
    chartDom.style.display = 'block';
    chartDom.style.position = 'relative';
    chartDom.style.visibility = 'visible';
    
    // 由于容器可能在Tab中，等待一小段时间再初始化
    return new Promise(resolve => {
      setTimeout(() => {
        try {
          // 再次检查尺寸
          if (chartDom.clientWidth === 0 || chartDom.clientHeight === 0) {
            console.warn('Chart container dimensions still zero, forcing dimensions');
            // 强制设置尺寸
            chartDom.style.width = '100%';
            chartDom.style.height = '200px';
            
            // 强制DOM重新计算尺寸
            chartDom.style.display = 'none';
            // 触发重排
            chartDom.offsetHeight;
            chartDom.style.display = 'block';
          }
          
          // 检查是否已经存在图表实例（通过DOM查找）
          try {
            const existingChart = echarts.getInstanceByDom(chartDom);
            if (existingChart) {
              console.log('Reusing existing chart instance');
              temperatureChart.value = existingChart;
              resolve(temperatureChart.value);
              return;
            }
          } catch (e) {
            console.warn('Error checking for existing chart instance:', e);
          }
          
          // 初始化echarts
          temperatureChart.value = echarts.init(chartDom);
          
          // Group points by orderNum and sort by time
          if (selectedPile.value && fullData.value && fullData.value.piles) {
            const pileData = fullData.value.piles.find(p => p.pile.pileId === selectedPile.value.pileId);
            if (pileData && pileData.points && pileData.points.length > 0) {
              // Group points by orderNum
              const pointsByOrderNum = {};
              pileData.points.forEach(pointData => {
                const point = pointData.point;
                if (point) {
                  const orderNum = point.orderNum || 0;
                  if (!pointsByOrderNum[orderNum]) {
                    pointsByOrderNum[orderNum] = [];
                  }
                  pointsByOrderNum[orderNum].push({
                    time: new Date(point.createTime).getTime(),
                    temp: point.concreteTemp || 0,
                    createTime: point.createTime
                  });
                }
              });
              
              // Sort each group by time
              Object.keys(pointsByOrderNum).forEach(key => {
                pointsByOrderNum[key].sort((a, b) => a.time - b.time);
              });
              
              // Prepare series and xAxis data
              const series = [];
              const allTimes = new Set();
              
              // Collect all unique timestamps
              Object.keys(pointsByOrderNum).forEach(orderNum => {
                pointsByOrderNum[orderNum].forEach(point => {
                  allTimes.add(point.createTime);
                });
              });
              
              // Sort timestamps
              const timeArray = Array.from(allTimes).sort();
              
              // Create a series for each orderNum
              Object.keys(pointsByOrderNum).forEach(orderNum => {
                const data = [];
                const points = pointsByOrderNum[orderNum];
                const pointMap = {};
                
                // Create a map of time to temperature
                points.forEach(point => {
                  pointMap[point.createTime] = point.temp;
                });
                
                // Fill data array with temperatures for each timestamp
                timeArray.forEach(time => {
                  if (pointMap[time] !== undefined) {
                    data.push(pointMap[time]);
    } else {
                    // Use null for missing values
                    data.push(null);
                  }
                });
                
                series.push({
                  name: `点位${orderNum}`,
                  type: 'line',
                  data: data,
                  smooth: true,
                  symbol: 'circle',
                  symbolSize: 5,
                  lineStyle: {
                    width: 2
                  }
                });
              });
              
              // Format time for display
              const formatTime = (time) => {
                const date = new Date(time);
                return `${date.getHours().toString().padStart(2, '0')}:${date.getMinutes().toString().padStart(2, '0')}:${date.getSeconds().toString().padStart(2, '0')}`;
              };
              
              const formattedTimes = timeArray.map(formatTime);
              
              // Set chart option
              const option = {
                title: {
                  text: '温度趋势',
                  left: 'center',
                  textStyle: {
                    color: '#67cfff',
                    fontSize: 16
                  }
                },
                tooltip: {
                  trigger: 'axis',
                  backgroundColor: 'rgba(26, 36, 52, 0.9)',
                  borderColor: '#2c3c53',
                  textStyle: {
                    color: '#fff'
                  },
                  formatter: function(params) {
                    let result = params[0].axisValue + '<br/>';
                    params.forEach(param => {
                      result += `${param.seriesName}: ${param.value !== null ? param.value + '°C' : '无数据'}<br/>`;
                    });
                    return result;
                  }
                },
                legend: {
                  data: Object.keys(pointsByOrderNum).map(key => `点位${key}`),
                  top: 30,
                  textStyle: {
                    color: '#fff'
                  }
                },
                grid: {
                  left: '3%',
                  right: '4%',
                  bottom: '3%',
                  containLabel: true
                },
                xAxis: {
                  type: 'category',
                  data: formattedTimes,
                  axisLine: {
                    lineStyle: {
                      color: '#67cfff'
                    }
                  },
                  axisLabel: {
                    color: '#fff'
                  }
                },
                yAxis: {
                  type: 'value',
                  name: '温度(°C)',
                  nameTextStyle: {
                    color: '#67cfff'
                  },
                  splitLine: {
                    lineStyle: {
                      color: 'rgba(44, 60, 83, 0.5)'
                    }
                  },
                  axisLine: {
                    lineStyle: {
                      color: '#67cfff'
                    }
                  },
                  axisLabel: {
                    color: '#fff'
                  }
                },
                series: series
              };
              
              temperatureChart.value.setOption(option);
              
              // 监听窗口大小变化，重绘图表
              window.addEventListener('resize', function() {
                if (temperatureChart.value) {
                  temperatureChart.value.resize();
                }
              });
              
              resolve(temperatureChart.value);
              return;
            }
          }
          
          // If there's no data, show empty chart
          const emptyOption = {
            title: {
              text: '温度趋势',
              left: 'center',
              textStyle: {
                color: '#67cfff',
                fontSize: 16
              }
            },
            grid: {
              left: '3%',
              right: '4%',
              bottom: '3%',
              containLabel: true
            },
            xAxis: {
              type: 'category',
              data: [],
              axisLine: {
                lineStyle: {
                  color: '#67cfff'
                }
              },
              axisLabel: {
                color: '#fff'
              }
            },
            yAxis: {
              type: 'value',
              name: '温度(°C)',
              nameTextStyle: {
                color: '#67cfff'
              },
              splitLine: {
                lineStyle: {
                  color: 'rgba(44, 60, 83, 0.5)'
                }
              },
              axisLine: {
                lineStyle: {
                  color: '#67cfff'
                }
              },
              axisLabel: {
                color: '#fff'
              }
            },
            series: []
          };
          temperatureChart.value.setOption(emptyOption);
          
          // 监听窗口大小变化，重绘图表
          window.addEventListener('resize', function() {
            if (temperatureChart.value) {
              temperatureChart.value.resize();
            }
          });
          
          resolve(temperatureChart.value);
  } catch (err) {
          console.error('Failed to initialize temperature trend chart in timeout:', err);
          resolve(null);
        }
      }, 500); // 延迟500ms确保DOM已渲染完成
    });
  } catch (err) {
    console.error('Failed to initialize temperature trend chart:', err);
    
    // If there's an error, show simple message
    const chartDom = document.getElementById('temperatureChart');
    if (chartDom) {
      chartDom.innerHTML = '<div style="text-align:center;color:#67cfff;padding:30px 0;">Chart loading failed</div>';
    }
    
    return null;
  }
};

// 更新温度趋势图
const updateTemperatureChart = async () => {
  try {
    // 获取图表DOM元素
    const chartDom = document.getElementById('temperatureChart');
    
    // 如果没有DOM元素，或没有选中的基桩，直接返回
    if (!chartDom || !selectedPile.value) {
      return;
    }
    
    // 检查是否需要重新初始化图表
    let needInitialize = false;
    
    // 如果图表实例不存在，需要初始化
    if (!temperatureChart.value) {
      needInitialize = true;
    } else {
      // 检查当前实例是否有效
      try {
        // 尝试获取DOM中的图表实例
        const existingInstance = echarts.getInstanceByDom(chartDom);
        if (!existingInstance || existingInstance !== temperatureChart.value) {
          // 如果不存在或不匹配，则需要重新初始化
          needInitialize = true;
        }
      } catch (e) {
        console.warn('检查图表实例失败，将重新初始化:', e);
        needInitialize = true;
      }
    }
    
    // 如果需要重新初始化
    if (needInitialize) {
      await initTemperatureChart();
      
      // 如果初始化后仍然没有图表实例，则退出
      if (!temperatureChart.value) {
        console.error('无法初始化温度图表');
        return;
      }
    }
    
    // 此时确保图表实例可用
    
    // 检查是否有相关数据
    if (fullData.value && fullData.value.piles) {
      const pileData = fullData.value.piles.find(p => p.pile.pileId === selectedPile.value.pileId);
      if (pileData && pileData.points && pileData.points.length > 0) {
        // 按点位顺序分组，并按时间排序
        const pointsByOrderNum = {};
        pileData.points.forEach(pointData => {
          const point = pointData.point;
          if (point) {
            const orderNum = point.orderNum || 0;
            if (!pointsByOrderNum[orderNum]) {
              pointsByOrderNum[orderNum] = [];
            }
            pointsByOrderNum[orderNum].push({
              time: new Date(point.createTime).getTime(),
              temp: point.concreteTemp || 0,
              createTime: point.createTime
            });
          }
        });
        
        // 按时间排序
        Object.keys(pointsByOrderNum).forEach(key => {
          pointsByOrderNum[key].sort((a, b) => a.time - b.time);
        });
        
        // 准备系列和X轴数据
        const series = [];
        const allTimes = new Set();
        
        // 收集所有时间戳
        Object.keys(pointsByOrderNum).forEach(orderNum => {
          pointsByOrderNum[orderNum].forEach(point => {
            allTimes.add(point.createTime);
          });
        });
        
        // 排序时间戳
        const timeArray = Array.from(allTimes).sort();
        
        // 为每个orderNum创建系列
        Object.keys(pointsByOrderNum).forEach(orderNum => {
          const data = [];
          const points = pointsByOrderNum[orderNum];
          const pointMap = {};
          
          // 创建时间到温度的映射
          points.forEach(point => {
            pointMap[point.createTime] = point.temp;
          });
          
          // 用温度填充数据数组
          timeArray.forEach(time => {
            if (pointMap[time] !== undefined) {
              data.push(pointMap[time]);
            } else {
              data.push(null);
            }
          });
          
          series.push({
            name: `点位${orderNum}`,
            type: 'line',
            data: data,
            smooth: true,
            symbol: 'circle',
            symbolSize: 5,
            lineStyle: {
              width: 2
            }
          });
        });
        
        // 格式化时间显示
        const formatTime = (time) => {
          const date = new Date(time);
          return `${date.getHours().toString().padStart(2, '0')}:${date.getMinutes().toString().padStart(2, '0')}:${date.getSeconds().toString().padStart(2, '0')}`;
        };
        
        const formattedTimes = timeArray.map(formatTime);
        
        // 更新图表选项
        temperatureChart.value.setOption({
          xAxis: {
            data: formattedTimes
          },
          legend: {
            data: Object.keys(pointsByOrderNum).map(key => `点位${key}`)
          },
          series: series
        });
        
        return;
      }
    }
    
    // 如果没有数据，则初始化空图表
    await initTemperatureChart();
  } catch (error) {
    console.error("更新温度图表失败:", error);
    // 出错时尝试重新初始化
    await initTemperatureChart();
  }
};

// 监听选中基桩变化，更新温度趋势图 - 使用防抖处理
const updateChartDebounced = (() => {
  let timeout;
  return () => {
    clearTimeout(timeout);
    timeout = setTimeout(() => {
      if (selectedPile.value) {
        console.log(`基桩变更触发图表更新: ${selectedPile.value.pileId}`);
        updateTemperatureChart();
      }
    }, 200); // 200ms防抖时间
  };
})();

// 使用防抖的watch
watch(() => selectedPile.value?.pileId, (newVal, oldVal) => {
  if (newVal !== oldVal) {
    updateChartDebounced();
  }
});

// 页面挂载时执行
onMounted(() => {
  console.log('页面挂载，开始初始化...');
  // 更新时间
  updateDateTime();
  const timer = setInterval(updateDateTime, 1000);
  
  // 设置加载状态
  loading.page = true;
  error.value = '';
  
  // 优化初始化逻辑，使用async/await确保顺序执行
  setTimeout(async () => {
    try {
      console.log('开始页面初始化...');
      
      // 1. 首先获取设备数据
      await fetchDevices();
      console.log('设备数据获取成功');
      
      // 2. 等待DOM完全渲染
      await nextTick();
      
      // 3. 添加一个小延迟确保布局已经完全计算
      await new Promise(resolve => setTimeout(resolve, 300));
      
      // 4. 初始化地图
      await initMap();
      console.log('地图初始化成功');
      
      // 5. 初始化温度趋势图
      await initTemperatureChart();
      console.log('温度图表初始化成功');
      
      // 6. 更新地图标记
      if (fullData.value && fullData.value.device && map.value && AMapInstance.value) {
        updateMapMarkers();
        console.log('地图标记更新成功');
      } else {
        console.warn('缺少更新地图标记所需的数据或组件');
      }
      
      // 7. 如果已经有设备ID，则建立WebSocket连接
      if (selectedDeviceId.value) {
        setupWebSocket();
        console.log('WebSocket连接已建立');
      }
      
      // 8. 检查初始化状态
      const hasDeviceData = deviceOptions.value && deviceOptions.value.length > 0;
      const hasMap = map.value !== null;
      const hasChart = temperatureChart.value !== null;
      
      if (!hasDeviceData && !hasMap && !hasChart) {
        throw new Error('所有关键组件初始化失败，请检查网络连接或刷新页面');
      }
      
      console.log('页面初始化完成');
      loading.page = false;
    } catch (err) {
      console.error('页面初始化失败:', err);
      error.value = `页面初始化失败: ${err.message || '未知错误'}`;
      loading.page = false;
    }
  }, 500); // 延迟500ms确保DOM已渲染
  
  // 窗口大小变化时重绘图表
  const resizeHandler = () => {
    // 在执行resize操作之前，先延迟一点时间，确保DOM尺寸已更新
    setTimeout(() => {
      if (temperatureChart.value) {
        console.log('窗口大小变化，重绘温度图表');
        temperatureChart.value.resize();
      }
      // 地图自适应大小
      if (map.value) {
        map.value.resize();
      }
    }, 200);
  };
  
  window.addEventListener('resize', resizeHandler);
  
  // 保存计时器引用和移除事件监听
  return () => {
    clearInterval(timer);
    window.removeEventListener('resize', resizeHandler);
  };
});

// 页面卸载前清理
onUnmounted(() => {
  // 关闭WebSocket连接
  closeWebSocketConnection();
  
  // 销毁地图实例
  if (map.value) {
    map.value.destroy();
    map.value = null;
  }
  
  // 销毁图表实例
  if (temperatureChart.value) {
    temperatureChart.value.dispose();
    temperatureChart.value = null;
  }
  
  // 清理数据
  fullData.value = null;
  deviceOptions.value = [];
  piles.value = [];
  points.value = [];
  alarms.value = [];
});
</script>

<style lang="scss" scoped>
@import 'animate.css';

// 颜色变量
$primary-color: #67cfff;
$bg-color: #1a2434;
$panel-bg-color: rgba(26, 36, 52, 0.8);
$border-color: #2c3c53;
$font-color: #fff;

.device-monitor {
  width: 100%;
  height: 100%;
  min-height: calc(100vh);
  background: $bg-color;
  color: $font-color;
  padding: 0;
  margin: 0;
  overflow: hidden;
  position: relative;
  font-family: "Microsoft YaHei", sans-serif;
  display: flex;
  flex-direction: column;
  
  // 顶部数据区域
  .data-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    height: 80px;
    background: rgba(12, 20, 33, 0.9);
    padding: 0 20px;
    border-bottom: 1px solid $border-color;
    box-shadow: 0 2px 10px rgba(0, 0, 0, 0.3);
    flex-shrink: 0;
    
    .header-left {
      .title {
        font-size: 24px;
        font-weight: bold;
        color: $primary-color;
        text-shadow: 0 0 10px rgba(103, 207, 255, 0.5);
        animation: fadeIn 1s;
      }
      
      .time {
        font-size: 14px;
        color: #aaa;
        margin-top: 5px;
      }
    }
    
    .header-center {
      display: flex;
      justify-content: center;
      align-items: center;
      
      .stat-item {
        text-align: center;
        margin: 0 15px;
        animation: fadeInUp 1s;
        
        .stat-num {
          font-size: 26px;
          font-weight: bold;
          color: $primary-color;
          text-shadow: 0 0 5px rgba(103, 207, 255, 0.3);
          
          &.alarm-count {
            color: #f56c6c;
            text-shadow: 0 0 5px rgba(245, 108, 108, 0.5);
            animation: pulse 2s infinite;
          }
        }
        
        .stat-label {
          font-size: 14px;
          color: #fff;
        }
      }
    }
    
    .header-right {
      width: 200px;
      text-align: right;
      
      :deep(.el-select) {
        width: 100%;
        
        .el-input {
          background: rgba(15, 25, 41, 0.8);
          
          .el-input__inner {
            background: transparent;
            color: $font-color;
            border-color: $border-color;
          }
        }
      }
    }
  }
  
  // 内容区域布局
  .device-content {
    display: flex;
    flex: 1;
    height: calc(75vh - 80px); // 修改为减去顶部导航栏高度，增加整体容器高度
    
    // 左侧面板
    .left-panel {
      width: 15%;
      padding: 15px;
      background: $panel-bg-color;
      border-right: 1px solid $border-color;
      overflow-y: auto;
      box-shadow: 2px 0 10px rgba(0, 0, 0, 0.2);
      flex-shrink: 0;
      
      .device-info-panel {
        background: rgba(15, 25, 41, 0.7);
        border-radius: 4px;
        border: 1px solid $border-color;
        padding: 10px;
        margin-bottom: 20px;
        box-shadow: inset 0 0 10px rgba(0, 0, 0, 0.3);
        
        :deep(.el-descriptions) {
          background: transparent;
          
          .el-descriptions-item__label {
            background: rgba(15, 25, 41, 0.8);
            color: $primary-color;
            font-weight: normal;
          }
          
          .el-descriptions-item__content {
            background: rgba(15, 25, 41, 0.5);
            color: $font-color;
          }
        }
      }
      
      .pile-list {
        height: 250px;
        overflow-y: auto;
        margin-bottom: 20px;
        background: rgba(15, 25, 41, 0.7);
        border-radius: 4px;
        border: 1px solid $border-color;
        padding: 5px;
        box-shadow: inset 0 0 10px rgba(0, 0, 0, 0.3);
        
        .pile-item {
          display: flex;
          align-items: center;
          padding: 10px;
          margin-bottom: 5px;
          background: rgba(15, 25, 41, 0.8);
          border-radius: 4px;
          cursor: pointer;
          transition: all 0.3s;
          
          &:hover {
            background: rgba(44, 60, 83, 0.8);
            transform: translateY(-2px);
            box-shadow: 0 5px 10px rgba(0, 0, 0, 0.2);
          }
          
          &.active {
            border-left: 3px solid $primary-color;
            background: rgba(44, 60, 83, 0.8);
          }
          
          .pile-status {
            width: 12px;
            height: 12px;
            border-radius: 50%;
            margin-right: 10px;
            
            &.status-normal {
              background: #67c23a;
              box-shadow: 0 0 10px rgba(103, 194, 58, 0.8);
            }
            
            &.status-fault {
              background: #f56c6c;
              box-shadow: 0 0 10px rgba(245, 108, 108, 0.8);
            }
          }
          
          .pile-info {
            flex: 1;
            
            .pile-name {
              font-size: 16px;
              color: $font-color;
              margin-bottom: 5px;
            }
            
            .pile-code {
              font-size: 12px;
              color: #aaa;
            }
          }
        }
      }
      
      .environment-info {
        background: rgba(15, 25, 41, 0.7);
        border-radius: 4px;
        border: 1px solid $border-color;
        padding: 15px;
        margin-bottom: 20px;
        box-shadow: inset 0 0 10px rgba(0, 0, 0, 0.3);
        
        .env-item {
          display: flex;
          justify-content: space-between;
          align-items: center;
          padding: 8px 0;
          
          .env-label {
            font-size: 14px;
            color: #aaa;
          }
          
          .env-value {
            font-size: 18px;
            font-weight: bold;
            color: $primary-color;
          }
        }
      }
    }
    
    // 中间区域
    .center-panel {
      flex: 1;
      position: relative;
      height: calc(100vh - 80px);
      display: flex;
      flex-direction: column;
      
      // 地图区域
      .map-container {
        flex: 0 0 60%;
        position: relative;
        min-height: 300px;
        
        .amap-container {
          width: 100% !important;
          height: 100% !important;
        }
      }
      
      // 报警信息区域
      .alarm-container {
        flex: 0 0 40%;
        margin-top: 10px;
        background: rgba(15, 25, 41, 0.7);
        border-radius: 4px;
        border: 1px solid $border-color;
        padding: 10px;
        box-shadow: inset 0 0 10px rgba(0, 0, 0, 0.3);
        min-height: 200px;
        display: flex;
        flex-direction: column;
        overflow: hidden;
        
        .panel-title {
          display: flex;
          justify-content: space-between;
          align-items: center;
          font-size: 16px;
          color: $primary-color;
          margin-bottom: 10px;
          border-left: 4px solid $primary-color;
          padding-left: 10px;
          font-weight: bold;
          text-shadow: 0 0 5px rgba(103, 207, 255, 0.3);
          
          .alarm-badge {
            background-color: #f56c6c;
            color: #fff;
            font-size: 12px;
            font-weight: bold;
            border-radius: 10px;
            padding: 2px 8px;
            margin-left: 10px;
          }
        }
        
        .alarm-list {
          flex: 1;
          overflow-y: auto;
          padding-right: 5px;
          
          .alarm-item {
            background: rgba(26, 36, 52, 0.5);
            border-radius: 4px;
            padding: 8px 10px;
            margin-bottom: 5px;
            border: 1px solid $border-color;
            display: flex;
            flex-direction: column;
            cursor: pointer;
            transition: all 0.3s;
            
            &:hover {
              background: rgba(44, 60, 83, 0.8);
              transform: translateY(-2px);
              box-shadow: 0 5px 10px rgba(0, 0, 0, 0.2);
            }
            
            &.alarm-unconfirmed {
              border-left: 3px solid #e6a23c;
            }
            
            &.alarm-urgent {
              border-left: 3px solid #f56c6c;
            }
            
            .alarm-header {
              display: flex;
              justify-content: space-between;
              align-items: center;
              margin-bottom: 5px;
              
              .alarm-type {
                .el-tag {
                  font-size: 12px;
                  padding: 4px 8px;
                  border-radius: 6px;
                }
              }
              
              .alarm-time {
                font-size: 12px;
                color: #aaa;
              }
            }
            
            .alarm-content {
              font-size: 13px;
              color: $font-color;
              margin-bottom: 5px;
              line-height: 1.4;
            }
            
            .alarm-footer {
              display: flex;
              justify-content: space-between;
              align-items: center;
              font-size: 12px;
              color: #aaa;
              
              .alarm-source {
                flex: 1;
                text-overflow: ellipsis;
                overflow: hidden;
                white-space: nowrap;
              }
            }
          }
        }
        
        .no-alarm {
          display: flex;
          flex-direction: column;
          align-items: center;
          justify-content: center;
          height: 100%;
          color: #aaa;
          font-size: 14px;
          
          .el-icon-bell {
            font-size: 40px;
            margin-bottom: 10px;
          }
        }
      }
    }
    
    // 右侧面板
    .right-panel {
      width: 25%;
      padding: 15px;
      background: $panel-bg-color;
      border-left: 1px solid $border-color;
      overflow-y: auto;
      box-shadow: -2px 0 10px rgba(0, 0, 0, 0.2);
      flex-shrink: 0;
      display: flex; // 添加flex布局
      flex-direction: column; // 垂直排列子元素
      
      .point-list {
        margin-bottom: 10px; // 减小底部边距
        flex: 0 0 auto; // 不伸缩，保持原大小
      }
      
      :deep(.el-table) {
        background: transparent;
        border: 1px solid $border-color;
        margin-bottom: 20px;
        border-radius: 4px;
        overflow: hidden;
        box-shadow: inset 0 0 10px rgba(0, 0, 0, 0.3);
        
        .el-table__cell {
          background: rgba(15, 25, 41, 0.5);
          color: $font-color;
          border-bottom: 1px solid $border-color;
        }
        
        .el-table__row {
          cursor: pointer;
          transition: all 0.3s;
          
          &:hover {
            background-color: rgba(44, 60, 83, 0.8) !important;
          }
          
          &.selected-row {
            background-color: rgba(44, 60, 83, 0.8) !important;
            td {
              background-color: transparent;
            }
          }
        }
      }
      
      .chart-container {
        height: auto;
        min-height: 200px;
        margin-bottom: 15px;
        background: rgba(15, 25, 41, 0.7);
        border-radius: 4px;
        border: 1px solid $border-color;
        padding: 5px;
        box-shadow: inset 0 0 10px rgba(0, 0, 0, 0.3);
        display: flex;
        flex-direction: column;
        overflow: hidden;
        flex: 0 0 auto;
        
        :deep(.el-tabs__header) {
          background: transparent;
          border-bottom: 1px solid $border-color;
          margin-bottom: 10px;
        }
        
        :deep(.el-tabs__nav) {
          border: none;
        }
        
        :deep(.el-tabs__item) {
          color: #aaa;
          border: none;
          background: rgba(15, 25, 41, 0.5);
          margin-right: 5px;
          border-radius: 4px 4px 0 0;
          
          &.is-active {
            color: $primary-color;
            background: rgba(44, 60, 83, 0.8);
          }
          
          &:hover {
            color: $primary-color;
          }
        }
        
        .chart {
          height: 180px;
          min-height: 180px;
          width: 100%;
        }
        
        .point-detail {
          display: flex;
          flex-wrap: wrap;
          padding: 5px;
          overflow-y: auto;
          height: 180px;
          
          .detail-item {
            width: 50%;
            padding: 8px;
            
            .detail-label {
              font-size: 12px;
              color: #aaa;
              margin-bottom: 4px;
            }
            
            .detail-value {
              font-size: 14px;
              color: $primary-color;
              font-weight: bold;
            }
          }
        }
      }
      
      .video-container {
        flex: 1;
        margin-top: 15px;
        background: rgba(15, 25, 41, 0.7);
        border-radius: 4px;
        border: 1px solid $border-color;
        padding: 10px;
        box-shadow: inset 0 0 10px rgba(0, 0, 0, 0.3);
        display: flex;
        flex-direction: column;
        
        .video-content {
          flex: 1;
          display: flex;
          flex-direction: column;
          
          .video-player {
            flex: 1;
            width: 100%;
            background: #000;
            border-radius: 4px;
            overflow: hidden;
            position: relative;
            min-height: 200px;
            
            .video-placeholder {
              position: absolute;
              top: 0;
              left: 0;
              width: 100%;
              height: 100%;
              display: flex;
              flex-direction: column;
              align-items: center;
              justify-content: center;
              color: #aaa;
              
              .el-icon-video-camera {
                font-size: 48px;
                margin-bottom: 10px;
              }
            }
            
            .video-controls {
              position: absolute;
              bottom: 10px;
              left: 50%;
              transform: translateX(-50%);
              display: flex;
              gap: 10px;
              
              .el-button {
                background: rgba(0, 0, 0, 0.5);
                border: 1px solid rgba(255, 255, 255, 0.2);
                color: #fff;
                
                &:hover {
                  background: rgba(103, 207, 255, 0.2);
                  border-color: $primary-color;
                }
              }
            }
          }
          
          .no-video {
            flex: 1;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            color: #aaa;
            min-height: 200px;
            
            .el-icon-video-camera {
              font-size: 48px;
              margin-bottom: 10px;
            }
          }
        }
      }
    }
  }
  
  // 公共样式
  .panel-title {
    font-size: 18px;
    color: $primary-color;
    margin-bottom: 15px;
    border-left: 4px solid $primary-color;
    padding-left: 10px;
    font-weight: bold;
    text-shadow: 0 0 5px rgba(103, 207, 255, 0.3);
  }
}

@keyframes pulse {
  0% {
    opacity: 1;
    transform: scale(1);
  }
  50% {
    opacity: 0.8;
    transform: scale(1.1);
  }
  100% {
    opacity: 1;
    transform: scale(1);
  }
}

// 地图标记窗体样式
:deep(.map-info-window) {
  padding: 15px;
  background: rgba(26, 36, 52, 0.95);
  color: $font-color;
  border: 1px solid $border-color;
  border-radius: 4px;
  width: 250px;
  box-shadow: 0 0 15px rgba(0, 0, 0, 0.5);
  
  .info-title {
    font-size: 16px;
    font-weight: bold;
    color: $primary-color;
    margin-bottom: 10px;
    border-bottom: 1px solid $border-color;
    padding-bottom: 5px;
    text-shadow: 0 0 5px rgba(103, 207, 255, 0.3);
  }
  
  .info-content {
    p {
      margin: 5px 0;
      font-size: 14px;
    }
  }
  
  &.device-info {
    border-top: 3px solid #409EFF;
  }
  
  &.pile-info {
    border-top: 3px solid #67c23a;
  }
  
  &.point-info {
    border-top: 3px solid $primary-color;
  }
}

:deep(.amap-logo), :deep(.amap-copyright) {
  display: none !important;
}

// 加载状态和错误提示
.loading-container {
  display: flex;
  flex-direction: column;
  justify-content: center;
  align-items: center;
  height: 100vh; // 修改为全屏高度
  color: $primary-color;
  
  p {
    margin-top: 15px;
    font-size: 16px;
  }
}

.error-container {
  padding: 20px;
  max-width: 600px;
  margin: 50px auto;
  
  .error-actions {
    margin-top: 15px;
    text-align: right;
  }
}

// 标签卡样式
:deep(.custom-tabs) {
  .el-tabs__header {
    margin-bottom: 0;
  }
  
  .el-tabs__item {
    font-size: 14px;
    padding: 10px 20px;
    margin: 0 10px;
    border-radius: 4px;
    transition: all 0.3s;
    
    &:hover {
      background-color: rgba(44, 60, 83, 0.8);
    }
    
    &.is-active {
      background-color: rgba(44, 60, 83, 0.8);
    }
  }
}

// 视频监控部分样式
.video-container {
  margin-top: 20px;
  background: rgba(15, 25, 41, 0.7);
  border-radius: 4px;
  border: 1px solid $border-color;
  padding: 10px;
  box-shadow: inset 0 0 10px rgba(0, 0, 0, 0.3);
  min-height: 100px;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  
  .panel-title {
    font-size: 16px;
    color: $primary-color;
    margin-bottom: 10px;
    border-left: 4px solid $primary-color;
    padding-left: 10px;
    font-weight: bold;
    text-shadow: 0 0 5px rgba(103, 207, 255, 0.3);
  }
  
  .video-content {
    flex: 1;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    
    .video-player {
      width: 100%;
      height: 200px;
      background: rgba(15, 25, 41, 0.7);
      border-radius: 4px;
      border: 1px solid $border-color;
      overflow: hidden;
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      margin-bottom: 10px;
      
      .video-placeholder {
        display: flex;
        flex-direction: column;
        align-items: center;
        justify-content: center;
        color: #aaa;
        font-size: 14px;
        
        .el-icon-video-camera {
          font-size: 40px;
          margin-bottom: 10px;
        }
      }
      
      .video-controls {
        display: flex;
        justify-content: space-between;
        width: 100%;
        padding: 5px;
        background: rgba(15, 25, 41, 0.7);
        border-radius: 4px;
        border: 1px solid $border-color;
        
        .el-button {
          background: transparent;
          border: none;
          color: #aaa;
          cursor: pointer;
          transition: all 0.3s;
          
          &:hover {
            color: $primary-color;
          }
        }
      }
    }
    
    .no-video {
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      height: 100%;
      color: #aaa;
      font-size: 14px;
      
      .el-icon-video-camera {
        font-size: 40px;
        margin-bottom: 10px;
      }
    }
  }
}
</style>

