package com.ruoyi.device.service.impl;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.ruoyi.device.mapper.UserGroupMapper;
import com.ruoyi.device.domain.UserGroup;
import com.ruoyi.device.service.IUserGroupService;

/**
 * 用户设备分组关联Service业务层处理
 * 
 * @author ruoyi
 * @date 2024-06-24
 */
@Service
public class UserGroupServiceImpl implements IUserGroupService 
{
    @Autowired
    private UserGroupMapper userGroupMapper;

    /**
     * 查询用户设备分组关联
     * 
     * @param relationId 用户设备分组关联主键
     * @return 用户设备分组关联
     */
    @Override
    public UserGroup selectUserGroupByRelationId(Long relationId)
    {
        return userGroupMapper.selectUserGroupByRelationId(relationId);
    }

    /**
     * 查询用户设备分组关联列表
     * 
     * @param userGroup 用户设备分组关联
     * @return 用户设备分组关联
     */
    @Override
    public List<UserGroup> selectUserGroupList(UserGroup userGroup)
    {
        return userGroupMapper.selectUserGroupList(userGroup);
    }
    
    /**
     * 查询用户关联的设备分组ID列表
     * 
     * @param userId 用户ID
     * @return 设备分组ID集合
     */
    @Override
    public List<Long> selectGroupIdsByUserId(Long userId)
    {
        return userGroupMapper.selectGroupIdsByUserId(userId);
    }

    /**
     * 新增用户设备分组关联
     * 
     * @param userGroup 用户设备分组关联
     * @return 结果
     */
    @Override
    public int insertUserGroup(UserGroup userGroup)
    {
        return userGroupMapper.insertUserGroup(userGroup);
    }

    /**
     * 修改用户设备分组关联
     * 
     * @param userGroup 用户设备分组关联
     * @return 结果
     */
    @Override
    public int updateUserGroup(UserGroup userGroup)
    {
        return userGroupMapper.updateUserGroup(userGroup);
    }

    /**
     * 批量删除用户设备分组关联
     * 
     * @param relationIds 需要删除的用户设备分组关联主键
     * @return 结果
     */
    @Override
    public int deleteUserGroupByRelationIds(Long[] relationIds)
    {
        return userGroupMapper.deleteUserGroupByRelationIds(relationIds);
    }

    /**
     * 删除用户设备分组关联信息
     * 
     * @param relationId 用户设备分组关联主键
     * @return 结果
     */
    @Override
    public int deleteUserGroupByRelationId(Long relationId)
    {
        return userGroupMapper.deleteUserGroupByRelationId(relationId);
    }
    
    /**
     * 批量插入用户设备分组关联
     * 
     * @param userGroupList 用户设备分组关联列表
     * @return 结果
     */
    @Override
    public int batchUserGroup(List<UserGroup> userGroupList)
    {
        return userGroupMapper.batchUserGroup(userGroupList);
    }
    
    /**
     * 删除用户与设备分组的关联
     * 
     * @param userId 用户ID
     * @return 结果
     */
    @Override
    public int deleteUserGroupByUserId(Long userId)
    {
        return userGroupMapper.deleteUserGroupByUserId(userId);
    }

    /**
     * 删除设备分组关联用户
     * 
     * @param groupId 设备分组ID
     * @return 结果
     */
    @Override
    public int deleteUserGroupByGroupId(Long groupId)
    {
        return userGroupMapper.deleteUserGroupByGroupId(groupId);
    }
} 