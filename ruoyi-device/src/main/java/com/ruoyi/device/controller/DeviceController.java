package com.ruoyi.device.controller;

import java.text.MessageFormat;
import java.util.List;
import javax.servlet.http.HttpServletResponse;

import com.ruoyi.common.core.domain.R;
import com.ruoyi.device.domain.req.DeviceSetup;
import com.ruoyi.device.service.IDeviceCommunicationService;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import com.ruoyi.common.annotation.Log;
import com.ruoyi.common.core.controller.BaseController;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.common.enums.BusinessType;
import com.ruoyi.device.domain.Device;
import com.ruoyi.device.domain.DeviceOil;
import com.ruoyi.device.service.IDeviceService;
import com.ruoyi.device.service.IDeviceOilService;
import com.ruoyi.common.utils.poi.ExcelUtil;
import com.ruoyi.common.core.page.TableDataInfo;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import io.swagger.annotations.ApiParam;

/**
 * 设备信息Controller
 * 
 * @author ruoyi
 * @date 2024-06-24
 */
@Api(tags = "设备信息管理")
@RestController
@RequestMapping("/device/device")
public class DeviceController extends BaseController
{
    @Autowired
    private IDeviceService deviceService;
    
    @Autowired
    private IDeviceOilService deviceOilService;

    @Autowired
    private IDeviceCommunicationService deviceCommunicationService;

    /**
     * 查询设备信息列表
     */
    @ApiOperation(value = "获取设备列表", notes = "获取所有设备信息列表")
    @PreAuthorize("@ss.hasPermi('device:device:list')")
    @GetMapping("/list")
    public TableDataInfo list(Device device)
    {
        startPage();
        List<Device> list = deviceService.selectDeviceList(device);
        return getDataTable(list);
    }

    /**
     * 导出设备信息列表
     */
    @ApiOperation(value = "导出设备数据", notes = "导出所有设备信息数据")
    @PreAuthorize("@ss.hasPermi('device:device:export')")
    @Log(title = "设备信息", businessType = BusinessType.EXPORT)
    @PostMapping("/export")
    public void export(HttpServletResponse response, Device device)
    {
        List<Device> list = deviceService.selectDeviceList(device);
        ExcelUtil<Device> util = new ExcelUtil<Device>(Device.class);
        util.exportExcel(response, list, "设备信息数据");
    }

    /**
     * 获取设备信息详细信息
     */
    @ApiOperation(value = "获取设备详细信息", notes = "根据设备ID获取设备详细信息")
    @PreAuthorize("@ss.hasPermi('device:device:query')")
    @GetMapping(value = "/{deviceId}")
    public AjaxResult getInfo(@ApiParam(value = "设备ID", required = true) @PathVariable("deviceId") Long deviceId)
    {
        return success(deviceService.selectDeviceByDeviceId(deviceId));
    }
    
    /**
     * 获取设备油量历史数据
     */
    @ApiOperation(value = "获取设备油量历史", notes = "根据设备ID获取设备油量历史数据")
    @PreAuthorize("@ss.hasPermi('device:device:query')")
    @GetMapping(value = "/oil/history/{deviceId}")
    public TableDataInfo getOilHistory(@ApiParam(value = "设备ID", required = true) @PathVariable("deviceId") Long deviceId)
    {
        startPage();
        DeviceOil queryParams = new DeviceOil();
        queryParams.setDeviceId(deviceId);
        List<DeviceOil> list = deviceOilService.selectDeviceOilList(queryParams);
        return getDataTable(list);
    }

    /**
     * 新增设备信息
     */
    @ApiOperation(value = "新增设备", notes = "新增设备信息")
    @PreAuthorize("@ss.hasPermi('device:device:add')")
    @Log(title = "设备信息", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@ApiParam(value = "设备信息对象", required = true) @RequestBody Device device)
    {
        return toAjax(deviceService.insertDevice(device));
    }

    /**
     * 修改设备信息
     */
    @ApiOperation(value = "修改设备", notes = "修改设备信息")
    @PreAuthorize("@ss.hasPermi('device:device:edit')")
    @Log(title = "设备信息", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@ApiParam(value = "设备信息对象", required = true) @RequestBody Device device)
    {
        return toAjax(deviceService.updateDevice(device));
    }

    /**
     * 删除设备信息
     */
    @ApiOperation(value = "删除设备", notes = "根据设备ID删除设备信息")
    @PreAuthorize("@ss.hasPermi('device:device:remove')")
    @Log(title = "设备信息", businessType = BusinessType.DELETE)
	@DeleteMapping("/{deviceIds}")
    public AjaxResult remove(@ApiParam(value = "设备ID数组", required = true) @PathVariable Long[] deviceIds)
    {
        return toAjax(deviceService.deleteDeviceByDeviceIds(deviceIds));
    }

    /**
     * 获取设备配置
     */
    @ApiOperation(value = "获取设备配置", notes = "根据设备ID获取设备配置")
    @PreAuthorize("@ss.hasPermi('device:device:query')")
    @GetMapping(value = "/setup/{deviceSn}")
    public AjaxResult getSetup(@ApiParam(value = "设备SN", required = true) @PathVariable("deviceSn") String deviceSn)
    {
        String requestCommand = "<REQ>";
        String resultCommand = "";
        logger.info("【协议交互】向"+deviceSn+"发送信息："+requestCommand);
        try{
            resultCommand = deviceCommunicationService.sendCommand(
                    deviceSn,
                    "<REQ>",
                    5 // 5秒超时
            );
        }catch (Exception e){
            return AjaxResult.error("设备未响应");
        }

        if(resultCommand.isEmpty()){
            return AjaxResult.error("设备未响应");
        }

        logger.info("【协议交互】设备"+deviceSn+"返回信息："+resultCommand);

        DeviceSetup deviceSetup = null;

        // 解析协议
        try {
            deviceSetup = parseREQProtocol(resultCommand);
        } catch (Exception e) {
            return AjaxResult.error("返回协议解析失败");
        }

        deviceSetup.setDeviceSn(deviceSn);

        return AjaxResult.success("设备通讯成功", deviceSetup);
    }

    /**
     * 设置设备配置
     */
    @ApiOperation(value = "设置设备配置", notes = "根据设备ID设置设备配置")
    @PreAuthorize("@ss.hasPermi('device:device:edit')")
    @PostMapping("/setup/{deviceSn}")
    public AjaxResult edit(@ApiParam(value = "设备SN", required = true) @PathVariable("deviceSn") String deviceSn,
                           @ApiParam(value = "设备信息对象", required = true) @RequestBody DeviceSetup deviceSetup){
        String requestCommand =
                String.format("<CFG,%s%02d,%s%02d,%03d,%02d,%02d>",
                deviceSetup.getTempLow() >= 0 ?"+" :"-",
                Math.abs(deviceSetup.getTempLow()),
                deviceSetup.getTempHigh() >= 0 ?"+" :"-",
                Math.abs(deviceSetup.getTempHigh()),
                deviceSetup.getCoLimit(),
                deviceSetup.getOilLow(),
                deviceSetup.getUploadFrequency()
        );
        logger.info("【协议交互】向"+deviceSn+"发送信息："+requestCommand);
        String resultCommand = "";
        try{
            resultCommand = deviceCommunicationService.sendCommand(
                    deviceSn,
                    requestCommand,
                    5 // 5秒超时
            );
        }catch (Exception e){
            return AjaxResult.error("设备未响应");
        }

        if(resultCommand == ""){
            return AjaxResult.error("设备未响应");
        }

        logger.info("【协议交互】设备"+deviceSetup.getDeviceSn()+"返回信息："+resultCommand);

        // 返回设置后的对象
        DeviceSetup resultDeviceSetup = null;

        try {
            resultDeviceSetup = parseCFGProtocol(resultCommand);
        } catch (Exception e) {
            return AjaxResult.error("返回协议解析失败");
        }

        resultDeviceSetup.setDeviceSn(deviceSetup.getDeviceSn());

        return AjaxResult.success("设备设置成功", resultDeviceSetup);
    }

    private DeviceSetup parseCFGProtocol(String resultCommand) throws Exception {
        resultCommand = resultCommand.replace("<","");
        resultCommand = resultCommand.replace(">","");
        String[] parts = resultCommand.split(",");
        if(!"CFG".equals(parts[0]))
            throw new Exception("返回协议解析失败");
        String tempLow = parts[1];
        String tempHigh = parts[2];
        String coLimit = parts[3];
        String oilLow = parts[4];
        String uploadFrequency = parts[5];

        DeviceSetup deviceSetup = new DeviceSetup();

        deviceSetup.setTempLow(Integer.parseInt(tempLow));
        deviceSetup.setTempHigh(Integer.parseInt(tempHigh));
        deviceSetup.setCoLimit(Integer.parseInt(coLimit));
        deviceSetup.setOilLow(Integer.parseInt(oilLow));
        deviceSetup.setUploadFrequency(Integer.parseInt(uploadFrequency));

        return deviceSetup;
    }


    /**
     * 解析协议
     */
    private DeviceSetup parseREQProtocol(String resultCommand) throws Exception {
        resultCommand = resultCommand.replace("<","");
        resultCommand = resultCommand.replace(">","");
        String[] parts = resultCommand.split(",");

        if(!"REQ".equals(parts[0]))
            throw new Exception("返回协议解析失败");
        String tempLow = parts[1];
        String tempHigh = parts[2];
        String coLimit = parts[3];
        String oilLow = parts[4];
        String uploadFrequency = parts[5];

        DeviceSetup deviceSetup = new DeviceSetup();

        deviceSetup.setTempLow(Integer.parseInt(tempLow));
        deviceSetup.setTempHigh(Integer.parseInt(tempHigh));
        deviceSetup.setCoLimit(Integer.parseInt(coLimit));
        deviceSetup.setOilLow(Integer.parseInt(oilLow));
        deviceSetup.setUploadFrequency(Integer.parseInt(uploadFrequency));

        return deviceSetup;
    }


}