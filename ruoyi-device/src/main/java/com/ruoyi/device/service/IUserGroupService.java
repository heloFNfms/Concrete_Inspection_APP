package com.ruoyi.device.service;

import java.util.List;
import com.ruoyi.device.domain.UserGroup;

/**
 * 用户设备分组关联Service接口
 * 
 * @author ruoyi
 * @date 2024-06-24
 */
public interface IUserGroupService 
{
    /**
     * 查询用户设备分组关联
     * 
     * @param relationId 用户设备分组关联主键
     * @return 用户设备分组关联
     */
    public UserGroup selectUserGroupByRelationId(Long relationId);

    /**
     * 查询用户设备分组关联列表
     * 
     * @param userGroup 用户设备分组关联
     * @return 用户设备分组关联集合
     */
    public List<UserGroup> selectUserGroupList(UserGroup userGroup);
    
    /**
     * 查询用户关联的设备分组ID列表
     * 
     * @param userId 用户ID
     * @return 设备分组ID集合
     */
    public List<Long> selectGroupIdsByUserId(Long userId);

    /**
     * 新增用户设备分组关联
     * 
     * @param userGroup 用户设备分组关联
     * @return 结果
     */
    public int insertUserGroup(UserGroup userGroup);

    /**
     * 修改用户设备分组关联
     * 
     * @param userGroup 用户设备分组关联
     * @return 结果
     */
    public int updateUserGroup(UserGroup userGroup);

    /**
     * 批量删除用户设备分组关联
     * 
     * @param relationIds 需要删除的用户设备分组关联主键集合
     * @return 结果
     */
    public int deleteUserGroupByRelationIds(Long[] relationIds);

    /**
     * 删除用户设备分组关联信息
     * 
     * @param relationId 用户设备分组关联主键
     * @return 结果
     */
    public int deleteUserGroupByRelationId(Long relationId);
    
    /**
     * 批量插入用户设备分组关联
     * 
     * @param userGroupList 用户设备分组关联列表
     * @return 结果
     */
    public int batchUserGroup(List<UserGroup> userGroupList);
    
    /**
     * 删除用户与设备分组的关联
     * 
     * @param userId 用户ID
     * @return 结果
     */
    public int deleteUserGroupByUserId(Long userId);

    /**
     * 删除设备分组关联用户
     * 
     * @param groupId 设备分组ID
     * @return 结果
     */
    public int deleteUserGroupByGroupId(Long groupId);
} 