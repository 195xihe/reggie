package com.itheima.reggie.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.itheima.reggie.common.R;
import com.itheima.reggie.entity.Employee;
import com.itheima.reggie.service.EmployeeService;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.lang.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.util.DigestUtils;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpServletRequest;
import java.util.concurrent.ConcurrentHashMap;

@Slf4j
@RestController
@RequestMapping("/employee")
public class EmployeeController {

    @Autowired
    private EmployeeService employeeService;

    // ===== 练习2：登录失败次数限制 =====
    private static final int MAX_FAIL_COUNT = 5;          // 最大失败次数
    private static final long LOCK_DURATION = 5 * 60 * 1000L; // 锁定时长 5 分钟

    private static class FailRecord {
        int count;
        long firstFailTime;
    }

    private final ConcurrentHashMap<String, FailRecord> failMap = new ConcurrentHashMap<>();

    @PostMapping("/login")
    public R<Employee> login(HttpServletRequest request, @RequestBody Employee employee) {
        String username = employee.getUsername();

        //0.检查账号是否被锁定（5分钟内失败5次）
        FailRecord record = failMap.get(username);
        if (record != null && record.count >= MAX_FAIL_COUNT) {
            long elapsed = System.currentTimeMillis() - record.firstFailTime;
            if (elapsed < LOCK_DURATION) {
                long remain = (LOCK_DURATION - elapsed) / 1000;
                return R.error("账号已被锁定，请" + remain + "秒后再试");
            }
            // 锁定过期，重置
            failMap.remove(username);
        }

        //1.将页面提交的密码password进行MD5加密处理
        String password = employee.getPassword();
        password = DigestUtils.md5DigestAsHex(password.getBytes());

        //2.根据页面提交的用户名username查询数据库
        LambdaQueryWrapper<Employee> queryWrapper = new LambdaQueryWrapper<>();
        queryWrapper.eq(Employee::getUsername, username);
        Employee emp = employeeService.getOne(queryWrapper);

        if (emp == null || !emp.getPassword().equals(password)) {
            // 记录失败次数
            record = failMap.computeIfAbsent(username, k -> new FailRecord());
            if (record.count == 0) {
                record.firstFailTime = System.currentTimeMillis();
            }
            record.count++;
            int left = MAX_FAIL_COUNT - record.count;
            if (left > 0) {
                return R.error("用户名或密码错误！还可尝试" + left + "次");
            } else {
                return R.error("用户名或密码错误！账号已被锁定5分钟");
            }
        }

        //4.查看员工状态，如果为已禁用状态，则返回员工已禁用结果
        if (emp.getStatus() == 0) {
            return R.error("账号已禁用");
        }

        //5.登录成功，清除失败记录，将员工Id存入Session并返回员工信息
        failMap.remove(username);
        request.getSession().setAttribute("employee", emp.getId());
        return R.success(emp);
    }

    @PostMapping("/logout")
    public R<String> logout(HttpServletRequest request) {
        //清理Session中当前员工的id
        request.getSession().removeAttribute("employee");
        return R.success("退出成功");
    }

    //根据id获取员工信息（@PathVariable 路径参数）
    @GetMapping("/{id}")
    public R<Employee> getById(@PathVariable Long id) {
        return R.success(employeeService.getById(id));
    }
}