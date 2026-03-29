package com.example.demo.service.impl;

import com.example.demo.dto.PageResult;
import com.example.demo.dto.UserQueryRequest;
import com.example.demo.dto.UserRegisterRequest;
import com.example.demo.dto.UserResponse;
import com.example.demo.dto.UserUpdateRequest;
import com.example.demo.entity.User;
import com.example.demo.mapper.UserMapper;
import com.example.demo.service.UserService;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.BeanUtils;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

/**
 * 用户服务实现类
 */
@Service
@RequiredArgsConstructor
public class UserServiceImpl implements UserService {

    private final UserMapper userMapper;
    private final PasswordEncoder passwordEncoder;

    @Override
    @Transactional
    public UserResponse register(UserRegisterRequest request) {
        // 检查用户名是否已存在
        if (userMapper.countByUsername(request.getUsername()) > 0) {
            throw new RuntimeException("用户名已存在");
        }

        // 检查邮箱是否已存在
        if (userMapper.countByEmail(request.getEmail()) > 0) {
            throw new RuntimeException("邮箱已被注册");
        }

        // 创建用户
        User user = new User();
        user.setUsername(request.getUsername());
        user.setPassword(passwordEncoder.encode(request.getPassword()));
        user.setEmail(request.getEmail());
        user.setNickname(request.getNickname());
        user.setPhone(request.getPhone());
        user.setStatus(1);

        userMapper.insert(user);
        return convertToResponse(user);
    }

    @Override
    public UserResponse login(String username, String password) {
        User user = userMapper.selectByUsername(username);
        if (user == null) {
            throw new RuntimeException("用户名或密码错误");
        }

        if (!passwordEncoder.matches(password, user.getPassword())) {
            throw new RuntimeException("用户名或密码错误");
        }

        if (user.getStatus() == 0) {
            throw new RuntimeException("账号已被禁用");
        }

        return convertToResponse(user);
    }

    @Override
    public UserResponse getUserById(Long id) {
        User user = userMapper.selectById(id);
        if (user == null) {
            throw new RuntimeException("用户不存在");
        }
        return convertToResponse(user);
    }

    @Override
    public PageResult<UserResponse> getUserList(UserQueryRequest request) {
        // 构建查询条件
        User query = new User();
        query.setUsername(request.getUsername());
        query.setEmail(request.getEmail());
        query.setNickname(request.getNickname());
        query.setStatus(request.getStatus());

        // 计算总数
        int total = userMapper.count(query);

        // 查询所有数据（实际项目应该使用 PageHelper 插件或修改 Mapper XML 支持分页）
        List<User> users = userMapper.selectList(query);

        // 计算分页参数
        int offset = (request.getPageNum() - 1) * request.getPageSize();
        int pageSize = request.getPageSize();

        // 手动分页
        int fromIndex = Math.min(offset, users.size());
        int toIndex = Math.min(offset + pageSize, users.size());

        List<User> pagedUsers;
        if (fromIndex >= users.size()) {
            pagedUsers = List.of();
        } else {
            pagedUsers = users.subList(fromIndex, toIndex);
        }

        List<UserResponse> responses = pagedUsers.stream()
                .map(this::convertToResponse)
                .collect(Collectors.toList());

        return PageResult.of(responses, total, request.getPageNum(), request.getPageSize());
    }

    @Override
    @Transactional
    public UserResponse updateUser(Long id, UserUpdateRequest request) {
        User user = userMapper.selectById(id);
        if (user == null) {
            throw new RuntimeException("用户不存在");
        }

        // 检查用户名是否被其他用户占用
        User existUser = userMapper.selectByUsername(request.getUsername());
        if (existUser != null && !existUser.getId().equals(id)) {
            throw new RuntimeException("用户名已被占用");
        }

        // 检查邮箱是否被其他用户占用
        User existEmail = userMapper.selectByEmail(request.getEmail());
        if (existEmail != null && !existEmail.getId().equals(id)) {
            throw new RuntimeException("邮箱已被占用");
        }

        user.setUsername(request.getUsername());
        user.setEmail(request.getEmail());
        user.setNickname(request.getNickname());
        user.setPhone(request.getPhone());
        user.setAvatar(request.getAvatar());

        // 如果提供了状态，则更新状态
        if (request.getStatus() != null) {
            user.setStatus(request.getStatus());
        }

        // 如果提供了新密码，则更新密码
        if (request.getPassword() != null && !request.getPassword().isEmpty()) {
            user.setPassword(passwordEncoder.encode(request.getPassword()));
        }

        userMapper.update(user);
        return convertToResponse(user);
    }

    @Override
    @Transactional
    public void deleteUser(Long id) {
        User user = userMapper.selectById(id);
        if (user == null) {
            throw new RuntimeException("用户不存在");
        }
        userMapper.deleteById(id);
    }

    /**
     * 转换为响应对象
     */
    private UserResponse convertToResponse(User user) {
        UserResponse response = new UserResponse();
        BeanUtils.copyProperties(user, response);
        return response;
    }
}
