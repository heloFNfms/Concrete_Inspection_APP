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
import com.ruoyi.device.domain.PilePoint;
import com.ruoyi.device.service.IPilePointService;
import com.ruoyi.common.utils.poi.ExcelUtil;
import com.ruoyi.common.core.page.TableDataInfo;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import io.swagger.annotations.ApiParam;

/**
 * 点位信息Controller
 * 
 * @author ruoyi
 * @date 2024-06-24
 */
@Api(tags = "点位信息管理")
@RestController
@RequestMapping("/device/point")
public class PilePointController extends BaseController
{
    @Autowired
    private IPilePointService pilePointService;


    @Value("${pile.use-sub-table:false}")
    private boolean pileUseSubTable;

    /**
     * 查询点位信息列表
     */
    @ApiOperation(value = "获取点位列表", notes = "获取所有点位信息列表")
    @PreAuthorize("@ss.hasPermi('device:point:list')")
    @GetMapping("/list")
    public TableDataInfo list(PilePoint pilePoint)
    {
        startPage();

        List<PilePoint> list;

        if (pileUseSubTable) {
            // 处理时间范围：优先从参数中取，否则默认最近2个月
            LocalDateTime startTime;
            LocalDateTime endTime;

            Object startParam = pilePoint.getParams() != null ? pilePoint.getParams().get("startTime") : null;
            Object endParam = pilePoint.getParams() != null ? pilePoint.getParams().get("endTime") : null;

            try {
                if (startParam != null && endParam != null) {
                    startTime = LocalDateTime.parse(startParam.toString());
                    endTime = LocalDateTime.parse(endParam.toString());
                } else {
                    // 默认最近三个月
                    endTime = LocalDateTime.now();
                    startTime = endTime.minusMonths(2);
                }

                list = pilePointService.selectPilePointsByTimeRange(startTime, endTime);
            } catch (Exception e) {
                // 时间解析错误，返回空或错误提示
                logger.error("时间解析错误，请检查参数格式是否正确:",e);
                return getDataTable(Collections.emptyList());
            }

        } else {
            list = pilePointService.selectPilePointList(pilePoint);
        }

        return getDataTable(list);
    }
    
    /**
     * 根据基桩ID获取每个orderNum的最新点位数据
     */
    @ApiOperation(value = "根据基桩ID获取每个orderNum的最新点位数据", notes = "根据基桩ID获取每个orderNum的最新点位数据")
    @PreAuthorize("@ss.hasPermi('device:point:list')")
    @GetMapping("/listLatestByPileId")
    public TableDataInfo listLatestByPileId(@RequestParam("pileId") Long pileId)
    {
        List<PilePoint> list = pilePointService.selectLatestPilePointByPileId(pileId);
        return getDataTable(list);
    }
    
    /**
     * 根据基桩ID和orderNum查询点位历史数据
     */
    @ApiOperation(value = "根据基桩ID和orderNum查询点位历史数据", notes = "根据基桩ID和orderNum查询点位历史数据")
    @PreAuthorize("@ss.hasPermi('device:point:list')")
    @GetMapping("/historyByPileIdAndOrderNum")
    public TableDataInfo historyByPileIdAndOrderNum(
        @ApiParam(value = "基桩ID", required = true) @RequestParam("pileId") Long pileId,
        @ApiParam(value = "插入顺序", required = true) @RequestParam("orderNum") Integer orderNum)
    {
        startPage();
        PilePoint queryParams = new PilePoint();
        queryParams.setPileId(pileId);
        queryParams.setOrderNum(orderNum);
        List<PilePoint> list = pilePointService.selectPilePointListWithIndoorData(pileId, orderNum);
        return getDataTable(list);
    }

    /**
     * 导出点位信息列表
     */
    @ApiOperation(value = "导出点位数据", notes = "导出所有点位信息数据")
    @PreAuthorize("@ss.hasPermi('device:point:export')")
    @Log(title = "点位信息", businessType = BusinessType.EXPORT)
    @PostMapping("/export")
    public void export(HttpServletResponse response, PilePoint pilePoint) {
        List<PilePoint> list;

        if (pileUseSubTable) {
            // 默认最近三个月时间范围
            LocalDateTime endTime = LocalDateTime.now();
            LocalDateTime startTime = endTime.minusMonths(2);

            // 如果你有从请求参数传时间，这里也可以加解析逻辑

            list = pilePointService.selectPilePointsByTimeRange(startTime, endTime);
        } else {
            list = pilePointService.selectPilePointList(pilePoint);
        }

        ExcelUtil<PilePoint> util = new ExcelUtil<>(PilePoint.class);
        util.exportExcel(response, list, "点位信息数据");
    }


    /**
     * 获取点位信息详细信息
     */
    @ApiOperation(value = "获取点位详细信息", notes = "根据点位ID获取点位详细信息")
    @PreAuthorize("@ss.hasPermi('device:point:query')")
    @GetMapping(value = "/{pointId}")
    public AjaxResult getInfo(@ApiParam(value = "点位ID", required = true) @PathVariable("pointId") Long pointId) {

        return success(pilePointService.selectPilePointByPointId(pointId));

    }



    /**
     * 新增点位信息
     */
    @ApiOperation(value = "新增点位", notes = "新增点位信息")
    @PreAuthorize("@ss.hasPermi('device:point:add')")
    @Log(title = "点位信息", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@ApiParam(value = "点位信息对象", required = true) @RequestBody PilePoint pilePoint)
    {
        if(pileUseSubTable){
            return toAjax(pilePointService.insertPilePointWithSubTable(pilePoint));
        }else{
            return toAjax(pilePointService.insertPilePoint(pilePoint));
        }

    }

    @ApiOperation(value = "修改点位", notes = "修改点位信息")
    @PreAuthorize("@ss.hasPermi('device:point:edit')")
    @Log(title = "点位信息", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@ApiParam(value = "点位信息对象", required = true) @RequestBody PilePoint pilePoint) {
        if (pileUseSubTable) {
            String yearMonth = Optional.ofNullable(pilePoint.getCreateTime())
                    .map(t -> t.toInstant().atZone(ZoneId.systemDefault()).toLocalDate())
                    .map(t -> t.format(DateTimeFormatter.ofPattern("yyyyMM")))
                    .orElse(LocalDate.now().format(DateTimeFormatter.ofPattern("yyyyMM")));
            return toAjax(pilePointService.updateByYearMonth(pilePoint, yearMonth));
        } else {
            return toAjax(pilePointService.updatePilePoint(pilePoint));
        }
    }


    /**
     * 删除点位信息
     */
    @ApiOperation(value = "删除点位", notes = "根据点位ID删除点位信息")
    @PreAuthorize("@ss.hasPermi('device:point:remove')")
    @Log(title = "点位信息", businessType = BusinessType.DELETE)
	@DeleteMapping("/{pointIds}")
    public AjaxResult remove(@ApiParam(value = "点位ID数组", required = true) @PathVariable Long[] pointIds)
    {

        if (pileUseSubTable) {
            String currentYearMonth = LocalDate.now().format(DateTimeFormatter.ofPattern("yyyyMM"));
            return toAjax(pilePointService.deleteByYearMonthAndIds(currentYearMonth, pointIds));
        } else {
            return toAjax(pilePointService.deletePilePointByPointIds(pointIds));
        }

    }


}