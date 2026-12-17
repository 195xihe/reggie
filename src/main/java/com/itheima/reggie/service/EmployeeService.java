package com.itheima.reggie.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.itheima.reggie.entity.Employee;

import java.util.List;

public interface EmployeeService extends IService<Employee> {

    /**
     * 批量停用员工：按 id 数组把 status 置为 0
     */
    void disableByIds(List<Long> ids);
}