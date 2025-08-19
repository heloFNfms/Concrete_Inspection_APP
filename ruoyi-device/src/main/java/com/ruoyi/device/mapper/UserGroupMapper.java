package com.ruoyi.device.mapper;

import java.util.List;
import com.ruoyi.device.domain.UserGroup;

/**
 * 用户设备分组关联Mapper接口
 * 
 * @author ruoyi
 * @date 2024-06-24
 */
public interface UserGroupMapper 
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
     * 查询用户关联的设备分组列表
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
     * 删除用户设备分组关联
     * 
     * @param relationId 用户设备分组关联主键
     * @return 结果
     */
    public int deleteUserGroupByRelationId(Long relationId);

    /**
     * 批量删除用户设备分组关联
     * 
     * @param relationIds 需要删除的数据主键集合
     * @return 结果
     */
    public int deleteUserGroupByRelationIds(Long[] relationIds);
    
    /**
     * 批量新增用户设备分组关联
     * 
     * @param userGroupList 用户设备分组关联列表
     * @return 结果
     */
    public int batchUserGroup(List<UserGroup> userGroupList);
    
    /**
     * 通过用户ID删除用户设备分组关联
     * 
     * @param userId 用户ID
     * @return 结果
     */
    public int deleteUserGroupByUserId(Long userId);
    
    /**
     * 删除用户设备分组关联信息
     * 
     * @param groupId 设备分组ID
     * @return 结果
     */
    public int deleteUserGroupByGroupId(Long groupId);
} 