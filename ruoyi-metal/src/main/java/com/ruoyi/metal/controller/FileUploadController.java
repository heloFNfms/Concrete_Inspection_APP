package com.ruoyi.metal.controller;

import com.ruoyi.common.config.RuoYiConfig;
import com.ruoyi.common.core.domain.AjaxResult;
import com.ruoyi.common.utils.file.FileUploadUtils;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

@RestController
@RequestMapping("/metal/file")
public class FileUploadController {
    
    @Value("${ruoyi.profile}")
    private String uploadPath;

    /**
     * 图片上传
     */
    @PostMapping("/upload")
    public AjaxResult uploadImage(MultipartFile file) {
        try {
            if (file == null) {
                return AjaxResult.error("请选择要上传的文件");
            }
            // 获取文件原始名称
            String originalFilename = file.getOriginalFilename();
            
            // 上传文件路径 - 使用RuoYi默认的上传路径
            String filePath = RuoYiConfig.getProfile();
            
            // 上传并返回新文件名称
            String fileName = FileUploadUtils.upload(filePath, file);
            
            // 获取完整的访问路径
            String url = RuoYiConfig.getProfile() + fileName;
            
            AjaxResult ajax = AjaxResult.success();
            ajax.put("fileName", fileName);
            ajax.put("url", url);
            ajax.put("originalFilename", originalFilename);
            return ajax;
        } catch (Exception e) {
            return AjaxResult.error(e.getMessage());
        }
    }
} 