package com.itheima.reggie.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.itheima.reggie.common.R;
import com.itheima.reggie.entity.Employee;
import com.itheima.reggie.service.EmployeeService;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.lang.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

/**
 * 管理端员工查询
 */
@Slf4j
@RestController
@RequestMapping("/admin")
public class AdminEmployeeController {

    @Autowired
    private EmployeeService employeeService;

    /**
     * 带可选条件的员工列表
     * GET /admin/employees?name=&status=
     * name、status 均可为空，支持四种组合查询
     */
    @GetMapping("/employees")
    public R<List<Employee>> list(
            @RequestParam(required = false) String name,
            @RequestParam(required = false) Integer status) {

        LambdaQueryWrapper<Employee> queryWrapper = new LambdaQueryWrapper<>();
        queryWrapper.like(StringUtils.isNotBlank(name), Employee::getName, name);
        queryWrapper.eq(status != null, Employee::getStatus, status);
        queryWrapper.orderByAsc(Employee::getId);

        List<Employee> list = employeeService.list(queryWrapper);
        return R.success(list);
    }

    /**
     * 批量停用员工
     * PUT /admin/employees/disable，请求体是 id 数组
     * 例如：PUT /admin/employees/disable  Body: [1, 2]
     */
    @PutMapping("/employees/disable")
    public R<String> disable(@RequestBody List<Long> ids) {
        employeeService.disableByIds(ids);
        return R.success("批量停用成功");
    }
}
