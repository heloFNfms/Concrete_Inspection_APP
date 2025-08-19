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
import com.ruoyi.device.domain.PileIndoor;
import com.ruoyi.device.service.IPileIndoorService;
import com.ruoyi.common.utils.poi.ExcelUtil;
import com.ruoyi.common.core.page.TableDataInfo;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import io.swagger.annotations.ApiParam;

/**
 * 室内环境信息Controller
 *
 * @author ruoyi
 * @date 2024-06-24
 */
@Api(tags = "室内环境信息管理")
@RestController
@RequestMapping("/device/indoor")
public class PileIndoorController extends BaseController
{
    @Autowired
    private IPileIndoorService pileIndoorService;


    @Value("${pile.use-sub-table:false}")
    private boolean pileUseSubTable;

    /**
     * 查询室内环境信息列表
     */
    @ApiOperation(value = "获取室内环境列表", notes = "获取所有室内环境信息列表")
    @PreAuthorize("@ss.hasPermi('device:indoor:list')")
    @GetMapping("/list")
    public TableDataInfo list(PileIndoor pileIndoor)
    {
        startPage();

        List<PileIndoor> list;

        if (pileUseSubTable) {
            // 处理时间范围：优先从参数中取，否则默认最近2个月
            LocalDateTime startTime;
            LocalDateTime endTime;

            Object startParam = pileIndoor.getParams() != null ? pileIndoor.getParams().get("startTime") : null;
            Object endParam = pileIndoor.getParams() != null ? pileIndoor.getParams().get("endTime") : null;

            try {
                if (startParam != null && endParam != null) {
                    startTime = LocalDateTime.parse(startParam.toString());
                    endTime = LocalDateTime.parse(endParam.toString());
                } else {
                    // 默认最近三个月
                    endTime = LocalDateTime.now();
                    startTime = endTime.minusMonths(2);
                }

                list = pileIndoorService.selectPileIndoorsByTimeRange(startTime, endTime);
            } catch (Exception e) {
                // 时间解析错误，返回空或错误提示
                logger.error("时间解析错误，请检查参数格式是否正确:",e);
                return getDataTable(Collections.emptyList());
            }

        } else {
            list = pileIndoorService.selectPileIndoorList(pileIndoor);
        }

        return getDataTable(list);
    }

    /**
     * 导出室内环境信息列表
     */
    @ApiOperation(value = "导出室内环境数据", notes = "导出所有室内环境信息数据")
    @PreAuthorize("@ss.hasPermi('device:indoor:export')")
    @Log(title = "室内环境信息", businessType = BusinessType.EXPORT)
    @PostMapping("/export")
    public void export(HttpServletResponse response, PileIndoor pileIndoor) {
        List<PileIndoor> list;

        if (pileUseSubTable) {
            // 默认最近三个月时间范围
            LocalDateTime endTime = LocalDateTime.now();
            LocalDateTime startTime = endTime.minusMonths(2);

            // 如果你有从请求参数传时间，这里也可以加解析逻辑

            list = pileIndoorService.selectPileIndoorsByTimeRange(startTime, endTime);
        } else {
            list = pileIndoorService.selectPileIndoorList(pileIndoor);
        }

        ExcelUtil<PileIndoor> util = new ExcelUtil<>(PileIndoor.class);
        util.exportExcel(response, list, "室内环境信息数据");
    }

    /**
     * 获取室内环境信息详细信息
     */
    @ApiOperation(value = "获取室内环境详细信息", notes = "根据室内环境ID获取室内环境详细信息")
    @PreAuthorize("@ss.hasPermi('device:indoor:query')")
    @GetMapping(value = "/{indoorId}")
    public AjaxResult getInfo(@ApiParam(value = "室内环境ID", required = true) @PathVariable("indoorId") Long indoorId) {
        return success(pileIndoorService.selectPileIndoorByIndoorId(indoorId));
    }

    /**
     * 新增室内环境信息
     */
    @ApiOperation(value = "新增室内环境", notes = "新增室内环境信息")
    @PreAuthorize("@ss.hasPermi('device:indoor:add')")
    @Log(title = "室内环境信息", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@ApiParam(value = "室内环境信息对象", required = true) @RequestBody PileIndoor pileIndoor)
    {
        if(pileUseSubTable){
            return toAjax(pileIndoorService.insertPileIndoorWithSubTable(pileIndoor));
        }else{
            return toAjax(pileIndoorService.insertPileIndoor(pileIndoor));
        }

    }

    @ApiOperation(value = "修改室内环境", notes = "修改室内环境信息")
    @PreAuthorize("@ss.hasPermi('device:indoor:edit')")
    @Log(title = "室内环境信息", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@ApiParam(value = "室内环境信息对象", required = true) @RequestBody PileIndoor pileIndoor) {
        if (pileUseSubTable) {
            String yearMonth = Optional.ofNullable(pileIndoor.getCreateTime())
                    .map(t -> t.toInstant().atZone(ZoneId.systemDefault()).toLocalDate())
                    .map(t -> t.format(DateTimeFormatter.ofPattern("yyyyMM")))
                    .orElse(LocalDate.now().format(DateTimeFormatter.ofPattern("yyyyMM")));
            return toAjax(pileIndoorService.updateByYearMonth(pileIndoor, yearMonth));
        } else {
            return toAjax(pileIndoorService.updatePileIndoor(pileIndoor));
        }
    }




    /**
     * 删除室内环境信息
     */
    @ApiOperation(value = "删除室内环境", notes = "根据室内环境ID删除室内环境信息")
    @PreAuthorize("@ss.hasPermi('device:indoor:remove')")
    @Log(title = "室内环境信息", businessType = BusinessType.DELETE)
    @DeleteMapping("/{indoorIds}")
    public AjaxResult remove(@ApiParam(value = "室内环境ID数组", required = true) @PathVariable Long[] indoorIds)
    {

        if (pileUseSubTable) {
            String currentYearMonth = LocalDate.now().format(DateTimeFormatter.ofPattern("yyyyMM"));
            return toAjax(pileIndoorService.deleteByYearMonthAndIds(currentYearMonth, indoorIds));
        } else {
            return toAjax(pileIndoorService.deletePileIndoorByIndoorIds(indoorIds));
        }

    }
    
    /**
     * 根据基桩ID查询室内环境历史数据
     */
    @ApiOperation(value = "根据基桩ID获取室内环境历史数据", notes = "根据基桩ID查询历史室内环境数据")
    @PreAuthorize("@ss.hasPermi('device:indoor:list')")
    @GetMapping("/history/{pileId}")
    public TableDataInfo history(@ApiParam(value = "基桩ID", required = true) @PathVariable("pileId") Long pileId)
    {
        startPage();
        PileIndoor queryParams = new PileIndoor();
        queryParams.setPileId(pileId);
        List<PileIndoor> list = pileIndoorService.selectPileIndoorList(queryParams);
        return getDataTable(list);
    }


    

}