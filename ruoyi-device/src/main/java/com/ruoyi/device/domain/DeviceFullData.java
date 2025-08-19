package com.ruoyi.device.domain;

import java.util.ArrayList;
import java.util.List;

import io.swagger.annotations.ApiModel;
import io.swagger.annotations.ApiModelProperty;

/**
 * 设备完整数据对象，包含设备及其下属基桩和点位的所有数据
 * 
 * @author ruoyi
 */
@ApiModel(value = "DeviceFullData", description = "设备完整数据对象")
public class DeviceFullData {
    
    /** 设备信息 */
    @ApiModelProperty(value = "设备信息")
    private Device device;
    
    /** 设备最新油量数据 */
    @ApiModelProperty(value = "设备最新油量数据")
    private DeviceOil latestOil;
    
    /** 基桩列表 */
    @ApiModelProperty(value = "基桩列表")
    private List<PileFullData> piles = new ArrayList<>();
    
    /** 报警记录列表 */
    @ApiModelProperty(value = "报警记录列表")
    private List<AlarmRecord> alarms = new ArrayList<>();
    
    public Device getDevice() {
        return device;
    }
    
    public void setDevice(Device device) {
        this.device = device;
    }
    
    public DeviceOil getLatestOil() {
        return latestOil;
    }
    
    public void setLatestOil(DeviceOil latestOil) {
        this.latestOil = latestOil;
    }
    
    public List<PileFullData> getPiles() {
        return piles;
    }
    
    public void setPiles(List<PileFullData> piles) {
        this.piles = piles;
    }
    
    public List<AlarmRecord> getAlarms() {
        return alarms;
    }
    
    public void setAlarms(List<AlarmRecord> alarms) {
        this.alarms = alarms;
    }
    
    /**
     * 基桩完整数据，包含基桩信息及其点位信息
     */
    @ApiModel(value = "PileFullData", description = "基桩完整数据")
    public static class PileFullData {
        
        /** 基桩信息 */
        @ApiModelProperty(value = "基桩信息")
        private Pile pile;
        
        /** 基桩最新室内环境数据 */
        @ApiModelProperty(value = "基桩最新室内环境数据")
        private PileIndoor latestIndoor;
        
        /** 点位列表 */
        @ApiModelProperty(value = "点位列表")
        private List<PointFullData> points = new ArrayList<>();
        
        public Pile getPile() {
            return pile;
        }
        
        public void setPile(Pile pile) {
            this.pile = pile;
        }
        
        public PileIndoor getLatestIndoor() {
            return latestIndoor;
        }
        
        public void setLatestIndoor(PileIndoor latestIndoor) {
            this.latestIndoor = latestIndoor;
        }
        
        public List<PointFullData> getPoints() {
            return points;
        }
        
        public void setPoints(List<PointFullData> points) {
            this.points = points;
        }
    }
    
    /**
     * 点位完整数据，包含点位信息及其最新传感器数据
     */
    @ApiModel(value = "PointFullData", description = "点位完整数据")
    public static class PointFullData {
        
        /** 点位信息 */
        @ApiModelProperty(value = "点位信息")
        private PilePoint point;
        
        /** 最新传感器数据 */
        @ApiModelProperty(value = "最新传感器数据")
        private SensorData latestData;
        
        public PilePoint getPoint() {
            return point;
        }
        
        public void setPoint(PilePoint point) {
            this.point = point;
        }
        
        public SensorData getLatestData() {
            return latestData;
        }
        
        public void setLatestData(SensorData latestData) {
            this.latestData = latestData;
        }
    }
} 