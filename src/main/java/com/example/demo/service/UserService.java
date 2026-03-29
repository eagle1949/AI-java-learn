package com.example.demo.service;

import com.example.demo.dto.PageResult;
import com.example.demo.dto.UserQueryRequest;
import com.example.demo.dto.UserRegisterRequest;
import com.example.demo.dto.UserResponse;
import com.example.demo.dto.UserUpdateRequest;

/**
 * 用户服务接口
 */
public interface UserService {

    /**
     * 用户注册
     */
    UserResponse register(UserRegisterRequest request);

    /**
     * 用户登录
     */
    UserResponse login(String username, String password);

    /**
     * 根据ID查询用户
     */
    UserResponse getUserById(Long id);

    /**
     * 分页查询用户列表
     */
    PageResult<UserResponse> getUserList(UserQueryRequest request);

    /**
     * 更新用户信息
     */
    UserResponse updateUser(Long id, UserUpdateRequest request);

    /**
     * 删除用户
     */
    void deleteUser(Long id);
}
