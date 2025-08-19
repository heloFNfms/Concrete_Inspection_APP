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
import com.ruoyi.device.domain.Pile;
import com.ruoyi.device.domain.PileIndoor;
import com.ruoyi.device.service.IPileService;
import com.ruoyi.device.service.IPileIndoorService;
import com.ruoyi.common.utils.poi.ExcelUtil;
import com.ruoyi.common.core.page.TableDataInfo;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import io.swagger.annotations.ApiParam;

/**
 * 基桩信息Controller
 * 
 * @author ruoyi
 * @date 2024-06-24
 */
@Api(tags = "基桩信息管理")
@RestController
@RequestMapping("/device/pile")
public class PileController extends BaseController
{
    @Autowired
    private IPileService pileService;
    
    @Autowired
    private IPileIndoorService pileIndoorService;

    /**
     * 查询基桩信息列表
     */
    @ApiOperation(value = "获取基桩列表", notes = "获取所有基桩信息列表")
    @PreAuthorize("@ss.hasPermi('device:pile:list')")
    @GetMapping("/list")
    public TableDataInfo list(Pile pile)
    {
        startPage();
        List<Pile> list = pileService.selectPileList(pile);
        return getDataTable(list);
    }

    /**
     * 导出基桩信息列表
     */
    @ApiOperation(value = "导出基桩数据", notes = "导出所有基桩信息数据")
    @PreAuthorize("@ss.hasPermi('device:pile:export')")
    @Log(title = "基桩信息", businessType = BusinessType.EXPORT)
    @PostMapping("/export")
    public void export(HttpServletResponse response, Pile pile)
    {
        List<Pile> list = pileService.selectPileList(pile);
        ExcelUtil<Pile> util = new ExcelUtil<Pile>(Pile.class);
        util.exportExcel(response, list, "基桩信息数据");
    }

    /**
     * 获取基桩信息详细信息
     */
    @ApiOperation(value = "获取基桩详细信息", notes = "根据基桩ID获取基桩详细信息")
    @PreAuthorize("@ss.hasPermi('device:pile:query')")
    @GetMapping(value = "/{pileId}")
    public AjaxResult getInfo(@ApiParam(value = "基桩ID", required = true) @PathVariable("pileId") Long pileId)
    {
        return success(pileService.selectPileByPileId(pileId));
    }
    
    /**
     * 获取基桩室内环境历史数据
     */
    @ApiOperation(value = "获取室内环境历史", notes = "根据基桩ID获取室内环境历史数据")
    @PreAuthorize("@ss.hasPermi('device:pile:query')")
    @GetMapping(value = "/indoor/history/{pileId}")
    public TableDataInfo getIndoorHistory(@ApiParam(value = "基桩ID", required = true) @PathVariable("pileId") Long pileId)
    {
        startPage();
        PileIndoor queryParams = new PileIndoor();
        queryParams.setPileId(pileId);
        List<PileIndoor> list = pileIndoorService.selectPileIndoorList(queryParams);
        return getDataTable(list);
    }

    /**
     * 新增基桩信息
     */
    @ApiOperation(value = "新增基桩", notes = "新增基桩信息")
    @PreAuthorize("@ss.hasPermi('device:pile:add')")
    @Log(title = "基桩信息", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@ApiParam(value = "基桩信息对象", required = true) @RequestBody Pile pile)
    {
        if (pileService.checkPileNameUnique(pile.getPileName()) > 0) {
            return error("新增基桩'" + pile.getPileName() + "'失败，基桩名称已存在");
        }
        return toAjax(pileService.insertPile(pile));
    }

    /**
     * 修改基桩信息
     */
    @ApiOperation(value = "修改基桩", notes = "修改基桩信息")
    @PreAuthorize("@ss.hasPermi('device:pile:edit')")
    @Log(title = "基桩信息", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@ApiParam(value = "基桩信息对象", required = true) @RequestBody Pile pile)
    {
        if (pileService.checkPileNameUniqueExcludeSelf(pile.getPileName(), pile.getPileId()) > 0) {
            return error("修改基桩'" + pile.getPileName() + "'失败，基桩名称已存在");
        }
        return toAjax(pileService.updatePile(pile));
    }

    /**
     * 删除基桩信息
     */
    @ApiOperation(value = "删除基桩", notes = "根据基桩ID删除基桩信息")
    @PreAuthorize("@ss.hasPermi('device:pile:remove')")
    @Log(title = "基桩信息", businessType = BusinessType.DELETE)
	@DeleteMapping("/{pileIds}")
    public AjaxResult remove(@ApiParam(value = "基桩ID数组", required = true) @PathVariable Long[] pileIds)
    {
        return toAjax(pileService.deletePileByPileIds(pileIds));
    }
}