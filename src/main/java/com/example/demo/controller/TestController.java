package com.example.demo.controller;

import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

/**
 * 测试控制器 - 用于生成密码
 */
@RestController
@RequestMapping("/api/test")
public class TestController {

    private final PasswordEncoder passwordEncoder;

    public TestController(PasswordEncoder passwordEncoder) {
        this.passwordEncoder = passwordEncoder;
    }

    /**
     * 生成密码哈希
     * GET /api/test/password?pwd=123456
     */
    @GetMapping("/password")
    public String generatePassword(@RequestParam String pwd) {
        return passwordEncoder.encode(pwd);
    }

    /**
     * 验证密码
     * GET /api/test/verify?pwd=123456&hash=$2a$10$...
     */
    @GetMapping("/verify")
    public boolean verifyPassword(@RequestParam String pwd, @RequestParam String hash) {
        return passwordEncoder.matches(pwd, hash);
    }
}
