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
import com.ruoyi.device.domain.UserGroup;
import com.ruoyi.device.service.IUserGroupService;
import com.ruoyi.common.utils.poi.ExcelUtil;
import com.ruoyi.common.core.page.TableDataInfo;

/**
 * 用户设备分组关联Controller
 * 
 * @author ruoyi
 * @date 2024-06-24
 */
@RestController
@RequestMapping("/device/user/group")
public class UserGroupController extends BaseController
{
    @Autowired
    private IUserGroupService userGroupService;

    /**
     * 查询用户设备分组关联列表
     */
    @PreAuthorize("@ss.hasPermi('device:user:group:list')")
    @GetMapping("/list")
    public TableDataInfo list(UserGroup userGroup)
    {
        startPage();
        List<UserGroup> list = userGroupService.selectUserGroupList(userGroup);
        return getDataTable(list);
    }

    /**
     * 导出用户设备分组关联列表
     */
    @PreAuthorize("@ss.hasPermi('device:user:group:export')")
    @Log(title = "用户设备分组关联", businessType = BusinessType.EXPORT)
    @PostMapping("/export")
    public void export(HttpServletResponse response, UserGroup userGroup)
    {
        List<UserGroup> list = userGroupService.selectUserGroupList(userGroup);
        ExcelUtil<UserGroup> util = new ExcelUtil<UserGroup>(UserGroup.class);
        util.exportExcel(response, list, "用户设备分组关联数据");
    }

    /**
     * 获取用户设备分组关联详细信息
     */
    @PreAuthorize("@ss.hasPermi('device:user:group:query')")
    @GetMapping(value = "/{relationId}")
    public AjaxResult getInfo(@PathVariable("relationId") Long relationId)
    {
        return success(userGroupService.selectUserGroupByRelationId(relationId));
    }

    /**
     * 新增用户设备分组关联
     */
    @PreAuthorize("@ss.hasPermi('device:user:group:add')")
    @Log(title = "用户设备分组关联", businessType = BusinessType.INSERT)
    @PostMapping
    public AjaxResult add(@RequestBody UserGroup userGroup)
    {
        return toAjax(userGroupService.insertUserGroup(userGroup));
    }

    /**
     * 修改用户设备分组关联
     */
    @PreAuthorize("@ss.hasPermi('device:user:group:edit')")
    @Log(title = "用户设备分组关联", businessType = BusinessType.UPDATE)
    @PutMapping
    public AjaxResult edit(@RequestBody UserGroup userGroup)
    {
        return toAjax(userGroupService.updateUserGroup(userGroup));
    }

    /**
     * 删除用户设备分组关联
     */
    @PreAuthorize("@ss.hasPermi('device:user:group:remove')")
    @Log(title = "用户设备分组关联", businessType = BusinessType.DELETE)
	@DeleteMapping("/{relationIds}")
    public AjaxResult remove(@PathVariable Long[] relationIds)
    {
        return toAjax(userGroupService.deleteUserGroupByRelationIds(relationIds));
    }
    
    /**
     * 批量保存用户设备分组关联
     */
    @PreAuthorize("@ss.hasPermi('device:user:group:add')")
    @Log(title = "批量保存用户设备分组关联", businessType = BusinessType.INSERT)
    @PostMapping("/batchSave")
    public AjaxResult batchSave(@RequestBody List<UserGroup> userGroupList)
    {
        return toAjax(userGroupService.batchUserGroup(userGroupList));
    }
    
    /**
     * 获取用户关联的设备分组ID列表
     */
    @PreAuthorize("@ss.hasPermi('device:user:group:query')")
    @GetMapping(value = "/groupIds/{userId}")
    public AjaxResult getGroupIdsByUserId(@PathVariable("userId") Long userId)
    {
        List<Long> groupIds = userGroupService.selectGroupIdsByUserId(userId);
        return success(groupIds);
    }

    /**
     * 删除设备分组的所有关联用户
     */
    @PreAuthorize("@ss.hasPermi('device:user:group:remove')")
    @Log(title = "删除设备分组关联用户", businessType = BusinessType.DELETE)
    @DeleteMapping("/deleteByGroupId/{groupId}")
    public AjaxResult deleteByGroupId(@PathVariable("groupId") Long groupId)
    {
        return toAjax(userGroupService.deleteUserGroupByGroupId(groupId));
    }
} 