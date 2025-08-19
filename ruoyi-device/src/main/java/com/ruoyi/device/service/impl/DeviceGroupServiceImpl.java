package com.ruoyi.device.service.impl;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.ruoyi.device.mapper.DeviceGroupMapper;
import com.ruoyi.device.domain.DeviceGroup;
import com.ruoyi.device.service.IDeviceGroupService;

/**
 * 设备分组Service业务层处理
 * 
 * @author ruoyi
 * @date 2024-06-24
 */
@Service
public class DeviceGroupServiceImpl implements IDeviceGroupService 
{
    @Autowired
    private DeviceGroupMapper deviceGroupMapper;

    /**
     * 查询设备分组
     * 
     * @param groupId 设备分组主键
     * @return 设备分组
     */
    @Override
    public DeviceGroup selectDeviceGroupByGroupId(Long groupId)
    {
        return deviceGroupMapper.selectDeviceGroupByGroupId(groupId);
    }

    /**
     * 查询设备分组列表
     * 
     * @param deviceGroup 设备分组
     * @return 设备分组
     */
    @Override
    public List<DeviceGroup> selectDeviceGroupList(DeviceGroup deviceGroup)
    {
        return deviceGroupMapper.selectDeviceGroupList(deviceGroup);
    }

    /**
     * 新增设备分组
     * 
     * @param deviceGroup 设备分组
     * @return 结果
     */
    @Override
    public int insertDeviceGroup(DeviceGroup deviceGroup)
    {
        return deviceGroupMapper.insertDeviceGroup(deviceGroup);
    }

    /**
     * 修改设备分组
     * 
     * @param deviceGroup 设备分组
     * @return 结果
     */
    @Override
    public int updateDeviceGroup(DeviceGroup deviceGroup)
    {
        return deviceGroupMapper.updateDeviceGroup(deviceGroup);
    }

    /**
     * 批量删除设备分组
     * 
     * @param groupIds 需要删除的设备分组主键
     * @return 结果
     */
    @Override
    public int deleteDeviceGroupByGroupIds(Long[] groupIds)
    {
        return deviceGroupMapper.deleteDeviceGroupByGroupIds(groupIds);
    }

    /**
     * 删除设备分组信息
     * 
     * @param groupId 设备分组主键
     * @return 结果
     */
    @Override
    public int deleteDeviceGroupByGroupId(Long groupId)
    {
        return deviceGroupMapper.deleteDeviceGroupByGroupId(groupId);
    }
} 