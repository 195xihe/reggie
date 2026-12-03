package com.itheima.reggie.entity;

import com.baomidou.mybatisplus.annotation.TableId;
import lombok.Data;

import java.io.Serializable;

/**
 * 用户
 */
@Data
public class User implements Serializable {

    private static final long serialVersionUID = 1L;

    @TableId
    private Long id;

    private String name;

    private String phone;

    private String password;

    private String idNumber;

    private Integer sex;

    private String avatar;

    private Integer status;
}
