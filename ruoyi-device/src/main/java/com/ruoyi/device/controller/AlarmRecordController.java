package com.ruoyi.device.controller;

import java.util.List;
import javax.servlet.http.HttpServletResponse;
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
import com.ruoyi.device.domain.AlarmRecord;
import com.ruoyi.device.service.IAlarmRecordService;
import com.ruoyi.common.utils.poi.ExcelUtil;
import com.ruoyi.common.core.page.TableDataInfo;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import io.swagger.annotations.ApiParam;

/**
 * 报警记录Controller
 * 
 * @author ruoyi
 * @date 2024-06-25
 */
@Api(tags = "报警记录管理")
@RestController
@RequestMapping("/device/alarm")
public class AlarmRecordController extends BaseController
{
    @Autowired
    private IAlarmRecordService alarmRecordService;

    /**
     * 查询报警记录列表
     */
    @ApiOperation(value = "获取报警记录列表", notes = "获取所有报警记录列表")
    @PreAuthorize("@ss.hasPermi('device:alarm:list')")
    @GetMapping("/list")
    public TableDataInfo list(AlarmRecord alarmRecord)
    {
        startPage();
        List<AlarmRecord> list = alarmRecordService.selectAlarmRecordList(alarmRecord);
        return getDataTable(list);
    }
    
    /**
     * 查询未确认的报警记录列表
     */
    @ApiOperation(value = "获取未确认的报警记录列表", notes = "获取所有未确认的报警记录列表")
    @PreAuthorize("@ss.hasPermi('device:alarm:list')")
    @GetMapping("/unconfirmed")
    public TableDataInfo unconfirmedList(AlarmRecord alarmRecord)
    {
        startPage();
        List<AlarmRecord> list = alarmRecordService.selectUnconfirmedAlarmRecordList(alarmRecord);
        return getDataTable(list);
    }
    
    /**
     * 根据设备ID查询报警记录
     */
    @ApiOperation(value = "根据设备ID获取报警记录", notes = "根据设备ID获取报警记录列表")
    @PreAuthorize("@ss.hasPermi('device:alarm:list')")
    @GetMapping("/listByDeviceId/{deviceId}")
    public TableDataInfo listByDeviceId(@ApiParam(value = "设备ID", required = true) @PathVariable("deviceId") Long deviceId)
    {
        startPage();
        List<AlarmRecord> list = alarmRecordService.selectAlarmRecordByDeviceId(deviceId);
        return getDataTable(list);
    }

    /**
     * 导出报警记录列表
     */
    @ApiOperation(value = "导出报警记录数据", notes = "导出所有报警记录数据")
    @PreAuthorize("@ss.hasPermi('device:alarm:export')")
    @Log(title = "报警记录", businessType = BusinessType.EXPORT)
    @PostMapping("/export")
    public void export(HttpServletResponse response, AlarmRecord alarmRecord)
    {
        List<AlarmRecord> list = alarmRecordService.selectAlarmRecordList(alarmRecord);
        ExcelUtil<AlarmRecord> util = new ExcelUtil<AlarmRecord>(AlarmRecord.class);
        util.exportExcel(response, list, "报警记录数据");
    }

    /**
     * 获取报警记录详细信息
     */
    @ApiOperation(value = "获取报警记录详细信息", notes = "根据报警ID获取报警记录详细信息")
    @PreAuthorize("@ss.hasPermi('device:alarm:query')")
    @GetMapping(value = "/{alarmId}")
    public AjaxResult getInfo(@ApiParam(value = "报警ID", required = true) @PathVariable("alarmId") Long alarmId)
    {
        return success(alarmRecordService.selectAlarmRecordByAlarmId(alarmId));
    }

    /**
     * 新增报警记录
     */
    @ApiOperation(value = "新增报警记录", notes = "新增报警记录信息")
    @PreAuthorize("@ss.hasPermi('device:alarm:add')")
    @Log(title = "报警记录", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@ApiParam(value = "报警记录对象", required = true) @RequestBody AlarmRecord alarmRecord)
    {
        return toAjax(alarmRecordService.insertAlarmRecord(alarmRecord));
    }

    /**
     * 修改报警记录
     */
    @ApiOperation(value = "修改报警记录", notes = "修改报警记录信息")
    @PreAuthorize("@ss.hasPermi('device:alarm:edit')")
    @Log(title = "报警记录", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@ApiParam(value = "报警记录对象", required = true) @RequestBody AlarmRecord alarmRecord)
    {
        return toAjax(alarmRecordService.updateAlarmRecord(alarmRecord));
    }
    
    /**
     * 确认报警
     */
    @ApiOperation(value = "确认报警", notes = "确认报警记录")
    @PreAuthorize("@ss.hasPermi('device:alarm:confirm')")
    @Log(title = "报警确认", businessType = BusinessType.UPDATE)
    @PutMapping("/confirm/{alarmId}")
    public AjaxResult confirm(@ApiParam(value = "报警ID", required = true) @PathVariable Long alarmId)
    {
        AlarmRecord alarmRecord = new AlarmRecord();
        alarmRecord.setAlarmId(alarmId);
        return toAjax(alarmRecordService.confirmAlarmRecord(alarmRecord));
    }

    /**
     * 删除报警记录
     */
    @ApiOperation(value = "删除报警记录", notes = "根据报警ID删除报警记录")
    @PreAuthorize("@ss.hasPermi('device:alarm:remove')")
    @Log(title = "报警记录", businessType = BusinessType.DELETE)
	@DeleteMapping("/{alarmIds}")
    public AjaxResult remove(@ApiParam(value = "报警ID数组", required = true) @PathVariable Long[] alarmIds)
    {
        return toAjax(alarmRecordService.deleteAlarmRecordByAlarmIds(alarmIds));
    }
} 