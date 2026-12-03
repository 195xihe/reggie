package com.itheima.reggie.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.itheima.reggie.common.R;
import com.itheima.reggie.entity.User;
import com.itheima.reggie.service.UserService;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.lang.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.util.DigestUtils;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpSession;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.nio.file.StandardOpenOption;
import java.time.LocalDateTime;
import java.util.Random;

/**
 * 用户端控制器
 * 验证码：6 位随机数，存 Session，打印到控制台代替短信，不返回给前端
 */
@Slf4j
@RestController
@RequestMapping("/user")
public class UserController {

    @Autowired
    private UserService userService;

    /**
     * 发送验证码（注册 / 手机号验证用）
     * 生成 6 位随机数存入 Session，打印到控制台代替发短信，不下发给前端
     */
    @GetMapping("/sendCode")
    public R<String> sendCode(@RequestParam String phone, HttpSession session) {
        if (phone == null || !phone.matches("^1[3-9]\\d{9}$")) {
            return R.error("手机号格式不正确");
        }

        String code = String.format("%06d", new Random().nextInt(1000000));
        session.setAttribute(phone, code);

        // 本地调试用：控制台 + 文件双输出，避免 IDEA 控制台看不到日志；上线时删除
        String line = LocalDateTime.now() + "  手机号：" + phone + "，验证码：" + code + System.lineSeparator();
        System.out.print("【注册验证码】" + line);
        try {
            Files.write(Paths.get("D:/web/reggie/verify-code.txt"),
                    line.getBytes(StandardCharsets.UTF_8),
                    StandardOpenOption.CREATE, StandardOpenOption.APPEND);
        } catch (Exception e) {
            log.warn("验证码写入本地文件失败", e);
        }
        log.info("【验证码】手机号：{}，验证码：{}", phone, code);

        return R.success("验证码已发送");
    }

    /** 校验 Session 中的验证码，校验通过后立即销毁 */
    private R<String> checkCode(String phone, String code, HttpSession session) {
        if (StringUtils.isBlank(code)) {
            return R.error("请输入验证码");
        }
        String sessionCode = (String) session.getAttribute(phone);
        if (sessionCode == null) {
            return R.error("请先获取验证码");
        }
        if (!sessionCode.equals(code.trim())) {
            return R.error("验证码不正确");
        }
        session.removeAttribute(phone);
        return R.success("验证通过");
    }

    /**
     * 用户注册（手机号 + 验证码 + 密码）
     */
    @PostMapping("/register")
    public R<User> register(@RequestParam String phone,
                            @RequestParam String code,
                            @RequestParam String password,
                            @RequestParam(required = false) String name,
                            HttpSession session) {
        if (phone == null || !phone.matches("^1[3-9]\\d{9}$")) {
            return R.error("手机号格式不正确");
        }
        if (StringUtils.isBlank(password) || password.trim().length() < 6) {
            return R.error("密码长度不能少于 6 位");
        }

        R<String> check = checkCode(phone, code, session);
        if (check.getCode() == null || check.getCode() != 1) {
            return R.error(check.getMsg());
        }

        LambdaQueryWrapper<User> queryWrapper = new LambdaQueryWrapper<>();
        queryWrapper.eq(User::getPhone, phone);
        if (userService.count(queryWrapper) > 0) {
            return R.error("该手机号已注册");
        }

        User user = new User();
        user.setPhone(phone);
        user.setName(StringUtils.isNotBlank(name) ? name.trim() : ("用户" + phone.substring(7)));
        user.setPassword(DigestUtils.md5DigestAsHex(password.trim().getBytes()));
        user.setStatus(1);
        userService.save(user);

        log.info("【用户注册】手机号：{} 注册成功", phone);
        user.setPassword(null); // 不把密码哈希返回给前端
        return R.success(user);
    }

    /**
     * 手机号 + 密码登录（注册后的用户走这里）
     */
    @PostMapping("/loginByPassword")
    public R<User> loginByPassword(@RequestParam String phone,
                                   @RequestParam String password,
                                   HttpSession session) {
        if (phone == null || !phone.matches("^1[3-9]\\d{9}$")) {
            return R.error("手机号格式不正确");
        }
        if (StringUtils.isBlank(password)) {
            return R.error("请输入密码");
        }

        LambdaQueryWrapper<User> queryWrapper = new LambdaQueryWrapper<>();
        queryWrapper.eq(User::getPhone, phone);
        User user = userService.getOne(queryWrapper);
        if (user == null) {
            return R.error("用户不存在，请先注册");
        }

        String md5 = DigestUtils.md5DigestAsHex(password.trim().getBytes());
        if (!md5.equals(user.getPassword())) {
            return R.error("密码错误");
        }
        if (user.getStatus() != null && user.getStatus() == 0) {
            return R.error("账号已禁用");
        }

        session.setAttribute("user", user.getId());
        user.setPassword(null);
        log.info("【用户登录】手机号：{} 密码登录成功", phone);
        return R.success(user);
    }

    /**
     * 手机号 + 验证码登录（保留原有逻辑）
     */
    @PostMapping("/login")
    public R<String> login(@RequestParam String phone,
                           @RequestParam String code,
                           HttpSession session) {
        if (phone == null || !phone.matches("^1[3-9]\\d{9}$")) {
            return R.error("手机号格式不正确");
        }

        R<String> check = checkCode(phone, code, session);
        if (check.getCode() == null || check.getCode() != 1) {
            return R.error(check.getMsg());
        }

        log.info("【用户登录】手机号：{} 登录成功", phone);
        return R.success("登录成功");
    }
}
