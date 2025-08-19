package com.ruoyi.device.service.impl;

import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.ruoyi.device.mapper.DeviceMapper;
import com.ruoyi.device.mapper.UserDeviceMapper;
import com.ruoyi.device.mapper.PileMapper;
import com.ruoyi.device.mapper.DeviceOilMapper;
import com.ruoyi.device.domain.Device;
import com.ruoyi.device.domain.DeviceOil;
import com.ruoyi.device.service.IDeviceService;

/**
 * 设备信息Service业务层处理
 * 
 * @author ruoyi
 * @date 2024-06-24
 */
@Service
public class DeviceServiceImpl implements IDeviceService 
{
    @Autowired
    private DeviceMapper deviceMapper;
    
    @Autowired
    private UserDeviceMapper userDeviceMapper;
    
    @Autowired
    private PileMapper pileMapper;
    
    @Autowired
    private DeviceOilMapper deviceOilMapper;

    /**
     * 查询设备信息
     * 
     * @param deviceId 设备信息主键
     * @return 设备信息
     */
    @Override
    public Device selectDeviceByDeviceId(Long deviceId)
    {
        Device device = deviceMapper.selectDeviceByDeviceId(deviceId);
        if (device != null) {
            // 获取最新油量数据
            DeviceOil latestOil = deviceOilMapper.selectLatestDeviceOilByDeviceId(deviceId);
            if (latestOil != null) {
                device.setOilLevel(latestOil.getOilLevel());
            }
        }
        return device;
    }

    @Override
    public Device selectDeviceByDeviceCode(String deviceCode) {
        return deviceMapper.selectDeviceByDeviceCode(deviceCode);
    }

    /**
     * 查询设备信息列表
     * 
     * @param device 设备信息
     * @return 设备信息
     */
    @Override
    public List<Device> selectDeviceList(Device device)
    {
        List<Device> deviceList = deviceMapper.selectDeviceList(device);
        // 获取每个设备的最新油量数据
        for (Device dev : deviceList) {
            DeviceOil latestOil = deviceOilMapper.selectLatestDeviceOilByDeviceId(dev.getDeviceId());
            if (latestOil != null) {
                dev.setOilLevel(latestOil.getOilLevel());
            }
        }
        return deviceList;
    }

    /**
     * 新增设备信息
     * 
     * @param device 设备信息
     * @return 结果
     */
    @Override
    public int insertDevice(Device device)
    {
        return deviceMapper.insertDevice(device);
    }

    /**
     * 修改设备信息
     * 
     * @param device 设备信息
     * @return 结果
     */
    @Override
    public int updateDevice(Device device)
    {
        return deviceMapper.updateDevice(device);
    }

    /**
     * 批量删除设备信息
     * 
     * @param deviceIds 需要删除的设备信息主键
     * @return 结果
     */
    @Override
    @Transactional
    public int deleteDeviceByDeviceIds(Long[] deviceIds)
    {
        // 删除设备关联的用户关系
        userDeviceMapper.deleteUserDeviceByDeviceIds(deviceIds);
        // 删除设备关联的基桩
        pileMapper.deletePileByDeviceIds(deviceIds);
        // 删除设备关联的油量记录
        deviceOilMapper.deleteDeviceOilByDeviceIds(deviceIds);
        // 删除设备
        return deviceMapper.deleteDeviceByDeviceIds(deviceIds);
    }

    /**
     * 删除设备信息信息
     * 
     * @param deviceId 设备信息主键
     * @return 结果
     */
    @Override
    @Transactional
    public int deleteDeviceByDeviceId(Long deviceId)
    {
        // 删除设备关联的用户关系
        userDeviceMapper.deleteUserDeviceByDeviceId(deviceId);
        // 删除设备关联的基桩
        pileMapper.deletePileByDeviceId(deviceId);
        // 删除设备关联的油量记录
        deviceOilMapper.deleteDeviceOilByDeviceId(deviceId);
        // 删除设备
        return deviceMapper.deleteDeviceByDeviceId(deviceId);
    }
} 