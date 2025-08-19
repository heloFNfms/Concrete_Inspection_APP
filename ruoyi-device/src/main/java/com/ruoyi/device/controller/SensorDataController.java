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
import org.springframework.web.bind.annotation.RequestParam;
import com.ruoyi.common.annotation.Log;
import com.ruoyi.common.core.controller.BaseController;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.common.enums.BusinessType;
import com.ruoyi.device.domain.SensorData;
import com.ruoyi.device.service.ISensorDataService;
import com.ruoyi.common.utils.poi.ExcelUtil;
import com.ruoyi.common.core.page.TableDataInfo;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import io.swagger.annotations.ApiParam;

/**
 * 传感器数据Controller
 * 
 * @author ruoyi
 * @date 2024-06-24
 */
@Api(tags = "传感器数据管理")
@RestController
@RequestMapping("/device/data")
public class SensorDataController extends BaseController
{
    @Autowired
    private ISensorDataService sensorDataService;

    /**
     * 查询传感器数据列表
     */
    @ApiOperation(value = "获取传感器数据列表", notes = "获取所有传感器数据列表")
    @PreAuthorize("@ss.hasPermi('device:data:list')")
    @GetMapping("/list")
    public TableDataInfo list(SensorData sensorData)
    {
        startPage();
        List<SensorData> list = sensorDataService.selectSensorDataList(sensorData);
        return getDataTable(list);
    }

    /**
     * 根据基桩ID和orderNum查询传感器数据列表
     */
    @ApiOperation(value = "根据基桩ID和orderNum获取传感器数据列表", notes = "根据基桩ID和orderNum获取传感器数据列表")
    @PreAuthorize("@ss.hasPermi('device:data:list')")
    @GetMapping("/listByPileIdAndOrderNum")
    public TableDataInfo listByPileIdAndOrderNum(
        @ApiParam(value = "基桩ID", required = true) @RequestParam("pileId") Long pileId,
        @ApiParam(value = "插入顺序", required = true) @RequestParam("orderNum") Integer orderNum)
    {
        startPage();
        List<SensorData> list = sensorDataService.selectSensorDataListByPileIdAndOrderNum(pileId, orderNum);
        return getDataTable(list);
    }

    /**
     * 根据点位ID查询传感器数据列表
     */
    @ApiOperation(value = "根据点位ID获取传感器数据列表", notes = "根据点位ID获取传感器数据列表")
    @PreAuthorize("@ss.hasPermi('device:data:list')")
    @GetMapping("/listByPointId/{pointId}")
    public TableDataInfo listByPointId(@ApiParam(value = "点位ID", required = true) @PathVariable("pointId") Long pointId)
    {
        startPage();
        SensorData sensorData = new SensorData();
        sensorData.setPointId(pointId);
        List<SensorData> list = sensorDataService.selectSensorDataList(sensorData);
        return getDataTable(list);
    }

    /**
     * 导出传感器数据列表
     */
    @ApiOperation(value = "导出传感器数据", notes = "导出所有传感器数据")
    @PreAuthorize("@ss.hasPermi('device:data:export')")
    @Log(title = "传感器数据", businessType = BusinessType.EXPORT)
    @PostMapping("/export")
    public void export(HttpServletResponse response, SensorData sensorData)
    {
        List<SensorData> list = sensorDataService.selectSensorDataList(sensorData);
        ExcelUtil<SensorData> util = new ExcelUtil<SensorData>(SensorData.class);
        util.exportExcel(response, list, "传感器数据数据");
    }

    /**
     * 获取传感器数据详细信息
     */
    @ApiOperation(value = "获取传感器数据详细信息", notes = "根据传感器数据ID获取详细信息")
    @PreAuthorize("@ss.hasPermi('device:data:query')")
    @GetMapping(value = "/{dataId}")
    public AjaxResult getInfo(@ApiParam(value = "传感器数据ID", required = true) @PathVariable("dataId") Long dataId)
    {
        return success(sensorDataService.selectSensorDataByDataId(dataId));
    }

    /**
     * 新增传感器数据
     */
    @ApiOperation(value = "新增传感器数据", notes = "新增传感器数据信息")
    @PreAuthorize("@ss.hasPermi('device:data:add')")
    @Log(title = "传感器数据", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@ApiParam(value = "传感器数据对象", required = true) @RequestBody SensorData sensorData)
    {
        return toAjax(sensorDataService.insertSensorData(sensorData));
    }

    /**
     * 修改传感器数据
     */
    @ApiOperation(value = "修改传感器数据", notes = "修改传感器数据信息")
    @PreAuthorize("@ss.hasPermi('device:data:edit')")
    @Log(title = "传感器数据", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@ApiParam(value = "传感器数据对象", required = true) @RequestBody SensorData sensorData)
    {
        return toAjax(sensorDataService.updateSensorData(sensorData));
    }

    /**
     * 删除传感器数据
     */
    @ApiOperation(value = "删除传感器数据", notes = "根据传感器数据ID删除传感器数据信息")
    @PreAuthorize("@ss.hasPermi('device:data:remove')")
    @Log(title = "传感器数据", businessType = BusinessType.DELETE)
	@DeleteMapping("/{dataIds}")
    public AjaxResult remove(@ApiParam(value = "传感器数据ID数组", required = true) @PathVariable Long[] dataIds)
    {
        return toAjax(sensorDataService.deleteSensorDataByDataIds(dataIds));
    }
} 