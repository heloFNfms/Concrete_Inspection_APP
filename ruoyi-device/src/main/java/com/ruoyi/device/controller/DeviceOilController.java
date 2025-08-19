package com.ruoyi.device.controller;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.Collections;
import java.util.Comparator;
import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;
import javax.servlet.http.HttpServletResponse;

import com.ruoyi.common.utils.StringUtils;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import com.ruoyi.common.annotation.Log;
import com.ruoyi.common.core.controller.BaseController;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.common.enums.BusinessType;
import com.ruoyi.device.domain.DeviceOil;
import com.ruoyi.device.service.IDeviceOilService;
import com.ruoyi.common.utils.poi.ExcelUtil;
import com.ruoyi.common.core.page.TableDataInfo;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import io.swagger.annotations.ApiParam;

/**
 * 设备油量信息Controller
 *
 * @author ruoyi
 * @date 2024-06-24
 */
@Api(tags = "设备油量信息管理")
@RestController
@RequestMapping("/device/oil")
public class DeviceOilController extends BaseController
{
    @Autowired
    private IDeviceOilService deviceOilService;


    @Value("${device.oil.use-sub-table:false}")
    private boolean oilUseSubTable;

    /**
     * 查询设备油量信息列表
     */
    @ApiOperation(value = "获取设备油量列表", notes = "获取所有设备油量信息列表")
    @PreAuthorize("@ss.hasPermi('device:oil:list')")
    @GetMapping("/list")
    public TableDataInfo list(DeviceOil deviceOil)
    {
        startPage();

        List<DeviceOil> list;

        if (oilUseSubTable) {
            // 处理时间范围：优先从参数中取，否则默认最近2个月
            LocalDateTime startTime;
            LocalDateTime endTime;

            Object startParam = deviceOil.getParams() != null ? deviceOil.getParams().get("startTime") : null;
            Object endParam = deviceOil.getParams() != null ? deviceOil.getParams().get("endTime") : null;

            try {
                if (startParam != null && endParam != null) {
                    startTime = LocalDateTime.parse(startParam.toString());
                    endTime = LocalDateTime.parse(endParam.toString());
                } else {
                    // 默认最近三个月
                    endTime = LocalDateTime.now();
                    startTime = endTime.minusMonths(2);
                }

                list = deviceOilService.selectDeviceOilsByTimeRange(startTime, endTime);
            } catch (Exception e) {
                // 时间解析错误，返回空或错误提示
                logger.error("时间解析错误，请检查参数格式是否正确:",e);
                return getDataTable(Collections.emptyList());
            }

        } else {
            list = deviceOilService.selectDeviceOilList(deviceOil);
        }

        return getDataTable(list);
    }

    /**
     * 导出设备油量信息列表
     */
    @ApiOperation(value = "导出设备油量数据", notes = "导出所有设备油量信息数据")
    @PreAuthorize("@ss.hasPermi('device:oil:export')")
    @Log(title = "设备油量信息", businessType = BusinessType.EXPORT)
    @PostMapping("/export")
    public void export(HttpServletResponse response, DeviceOil deviceOil) {
        List<DeviceOil> list;

        if (oilUseSubTable) {
            // 默认最近三个月时间范围
            LocalDateTime endTime = LocalDateTime.now();
            LocalDateTime startTime = endTime.minusMonths(2);

            // 如果你有从请求参数传时间，这里也可以加解析逻辑

            list = deviceOilService.selectDeviceOilsByTimeRange(startTime, endTime);
        } else {
            list = deviceOilService.selectDeviceOilList(deviceOil);
        }

        ExcelUtil<DeviceOil> util = new ExcelUtil<>(DeviceOil.class);
        util.exportExcel(response, list, "设备油量信息数据");
    }



    /**
     * 获取设备油量信息详细信息
     */
    @ApiOperation(value = "获取设备油量详细信息", notes = "根据设备油量ID获取设备油量详细信息")
    @PreAuthorize("@ss.hasPermi('device:oil:query')")
    @GetMapping(value = "/{oilId}")
    public AjaxResult getInfo(@ApiParam(value = "设备油量ID", required = true) @PathVariable("oilId") Long oilId) {


        return success(deviceOilService.selectDeviceOilByOilId(oilId));

    }


    /**
     * 新增设备油量信息
     */
    @ApiOperation(value = "新增设备油量", notes = "新增设备油量信息")
    @PreAuthorize("@ss.hasPermi('device:oil:add')")
    @Log(title = "设备油量信息", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@ApiParam(value = "设备油量信息对象", required = true) @RequestBody DeviceOil deviceOil)
    {
        if(oilUseSubTable){
            return toAjax(deviceOilService.insertDeviceOilWithSubTable(deviceOil));
        }else{
            return toAjax(deviceOilService.insertDeviceOil(deviceOil));
        }

    }

    @ApiOperation(value = "修改设备油量", notes = "修改设备油量信息")
    @PreAuthorize("@ss.hasPermi('device:oil:edit')")
    @Log(title = "设备油量信息", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@ApiParam(value = "设备油量信息对象", required = true) @RequestBody DeviceOil deviceOil) {
        if (oilUseSubTable) {
            String yearMonth = Optional.ofNullable(deviceOil.getCreateTime())
                    .map(t -> t.toInstant().atZone(ZoneId.systemDefault()).toLocalDate())
                    .map(t -> t.format(DateTimeFormatter.ofPattern("yyyyMM")))
                    .orElse(LocalDate.now().format(DateTimeFormatter.ofPattern("yyyyMM")));
            return toAjax(deviceOilService.updateByYearMonth(deviceOil, yearMonth));
        } else {
            return toAjax(deviceOilService.updateDeviceOil(deviceOil));
        }
    }



    /**
     * 删除设备油量信息
     */
    @ApiOperation(value = "删除设备油量", notes = "根据设备油量ID删除设备油量信息")
    @PreAuthorize("@ss.hasPermi('device:oil:remove')")
    @Log(title = "设备油量信息", businessType = BusinessType.DELETE)
    @DeleteMapping("/{oilIds}")
    public AjaxResult remove(@ApiParam(value = "设备油量ID数组", required = true) @PathVariable Long[] oilIds)
    {

        if (oilUseSubTable) {
            String currentYearMonth = LocalDate.now().format(DateTimeFormatter.ofPattern("yyyyMM"));
            return toAjax(deviceOilService.deleteByYearMonthAndIds(currentYearMonth, oilIds));
        } else {
            return toAjax(deviceOilService.deleteDeviceOilByOilIds(oilIds));
        }

    }



    /**
     * 获取设备最新油量记录
     */
    @ApiOperation(value = "获取最新油量", notes = "根据设备ID获取最新油量记录")
    @PreAuthorize("@ss.hasPermi('device:oil:query')")
    @GetMapping(value = "/latest/{deviceId}")
    public AjaxResult getLatestOil(@ApiParam(value = "设备ID", required = true) @PathVariable("deviceId") Long deviceId)
    {
        if(oilUseSubTable){
            String currentYearMonth = LocalDate.now().format(DateTimeFormatter.ofPattern("yyyyMM"));
            return success(deviceOilService.selectLatestByDeviceIdAndYearMonth(deviceId, currentYearMonth));
        }else{
            return success(deviceOilService.selectLatestDeviceOilByDeviceId(deviceId));
        }
    }
}