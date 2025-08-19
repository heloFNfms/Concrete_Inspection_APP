package com.ruoyi.device.controller;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.ruoyi.common.core.controller.BaseController;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.device.domain.DeviceFullData;
import com.ruoyi.device.service.IDeviceDataWebSocketService;

import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import io.swagger.annotations.ApiParam;

/**
 * 设备数据WebSocket Controller
 * 
 * @author ruoyi
 */
@Api(tags = "设备数据WebSocket管理")
@RestController
@RequestMapping("/device/ws")
public class DeviceDataWebSocketController extends BaseController {
    
    @Autowired
    private IDeviceDataWebSocketService deviceDataWebSocketService;
    
    /**
     * 获取设备完整数据
     */
    @ApiOperation(value = "获取设备完整数据", notes = "获取设备及其下属的基桩、点位完整数据")
    @PreAuthorize("@ss.hasPermi('device:device:query')")
    @RequestMapping("/device/{deviceId}")
    public AjaxResult getDeviceFullData(@ApiParam(value = "设备ID", required = true) @PathVariable Long deviceId) {
        DeviceFullData deviceData = deviceDataWebSocketService.getDeviceFullData(deviceId);
        if (deviceData != null) {
            return success(deviceData);
        } else {
            return error("未找到设备数据");
        }
    }
    
    /**
     * 广播设备数据更新
     */
    @ApiOperation(value = "广播设备数据更新", notes = "向所有订阅该设备的WebSocket客户端推送最新数据")
    @PreAuthorize("@ss.hasPermi('device:device:edit')")
    @PostMapping("/broadcast/{deviceId}")
    public AjaxResult broadcastDeviceData(@ApiParam(value = "设备ID", required = true) @PathVariable Long deviceId) {
        deviceDataWebSocketService.broadcastDeviceData(deviceId);
        return success();
    }
} 