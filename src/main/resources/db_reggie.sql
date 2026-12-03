-- 瑞吉外卖数据库脚本
-- 对应 PPT 第 24 页，11 张数据表

DROP DATABASE IF EXISTS db_reggie;
CREATE DATABASE db_reggie;
USE db_reggie;

-- 1. 员工表
CREATE TABLE `employee` (
  `id` bigint NOT NULL COMMENT '主键',
  `name` varchar(32) COLLATE utf8_bin NOT NULL COMMENT '姓名',
  `username` varchar(32) COLLATE utf8_bin NOT NULL COMMENT '用户名',
  `password` varchar(64) COLLATE utf8_bin NOT NULL COMMENT '密码',
  `phone` varchar(11) COLLATE utf8_bin NOT NULL COMMENT '手机号',
  `sex` varchar(2) COLLATE utf8_bin NOT NULL COMMENT '性别',
  `id_number` varchar(18) COLLATE utf8_bin NOT NULL COMMENT '身份证号',
  `status` int NOT NULL DEFAULT '1' COMMENT '状态: 1为正常, 0为禁用',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_time` datetime NOT NULL COMMENT '更新时间',
  `create_user` bigint NOT NULL COMMENT '创建人',
  `update_user` bigint NOT NULL COMMENT '修改人',
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='员工信息';

-- 2. 分类表
CREATE TABLE `category` (
  `id` bigint NOT NULL COMMENT '主键',
  `type` int NOT NULL COMMENT '类型 1 菜品分类 2 套餐分类',
  `name` varchar(32) COLLATE utf8_bin NOT NULL COMMENT '分类名称',
  `sort` int NOT NULL DEFAULT '0' COMMENT '顺序',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_time` datetime NOT NULL COMMENT '更新时间',
  `create_user` bigint NOT NULL COMMENT '创建人',
  `update_user` bigint NOT NULL COMMENT '修改人',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='分类';

-- 3. 菜品表
CREATE TABLE `dish` (
  `id` bigint NOT NULL COMMENT '主键',
  `name` varchar(32) COLLATE utf8_bin NOT NULL COMMENT '菜品名称',
  `category_id` bigint NOT NULL COMMENT '菜品分类id',
  `price` decimal(8,2) NOT NULL COMMENT '价格',
  `code` varchar(32) COLLATE utf8_bin NOT NULL COMMENT '商品码',
  `image` varchar(300) COLLATE utf8_bin NOT NULL COMMENT '图片',
  `description` varchar(200) COLLATE utf8_bin DEFAULT NULL COMMENT '描述信息',
  `status` int NOT NULL DEFAULT '1' COMMENT '0 停售 1 起售',
  `sort` int NOT NULL DEFAULT '0' COMMENT '顺序',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_time` datetime NOT NULL COMMENT '更新时间',
  `create_user` bigint NOT NULL COMMENT '创建人',
  `update_user` bigint NOT NULL COMMENT '修改人',
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_dish_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='菜品';

-- 4. 菜品口味表
CREATE TABLE `dish_flavor` (
  `id` bigint NOT NULL COMMENT '主键',
  `dish_id` bigint NOT NULL COMMENT '菜品id',
  `name` varchar(32) COLLATE utf8_bin NOT NULL COMMENT '口味名称',
  `value` varchar(255) COLLATE utf8_bin DEFAULT NULL COMMENT '口味数据list',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_time` datetime NOT NULL COMMENT '更新时间',
  `create_user` bigint NOT NULL COMMENT '创建人',
  `update_user` bigint NOT NULL COMMENT '修改人',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='菜品口味';

-- 5. 套餐表
CREATE TABLE `setmeal` (
  `id` bigint NOT NULL COMMENT '主键',
  `category_id` bigint NOT NULL COMMENT '菜品分类id',
  `name` varchar(32) COLLATE utf8_bin NOT NULL COMMENT '套餐名称',
  `price` decimal(8,2) NOT NULL COMMENT '套餐价格',
  `code` varchar(32) COLLATE utf8_bin NOT NULL COMMENT '商品码',
  `image` varchar(300) COLLATE utf8_bin NOT NULL COMMENT '图片',
  `description` varchar(255) COLLATE utf8_bin DEFAULT NULL COMMENT '描述信息',
  `status` int NOT NULL DEFAULT '1' COMMENT '0 停售 1 起售',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_time` datetime NOT NULL COMMENT '更新时间',
  `create_user` bigint NOT NULL COMMENT '创建人',
  `update_user` bigint NOT NULL COMMENT '修改人',
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_setmeal_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='套餐';

-- 6. 套餐菜品关系表
CREATE TABLE `setmeal_dish` (
  `id` bigint NOT NULL COMMENT '主键',
  `setmeal_id` bigint NOT NULL COMMENT '套餐id',
  `dish_id` bigint NOT NULL COMMENT '菜品id',
  `name` varchar(32) COLLATE utf8_bin NOT NULL COMMENT '菜品名称 (冗余字段)',
  `price` decimal(8,2) NOT NULL COMMENT '菜品原价 (冗余字段)',
  `copies` int NOT NULL COMMENT '份数',
  `sort` int NOT NULL DEFAULT '0' COMMENT '顺序',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  `update_time` datetime NOT NULL COMMENT '更新时间',
  `create_user` bigint NOT NULL COMMENT '创建人',
  `update_user` bigint NOT NULL COMMENT '修改人',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='套餐菜品关系';

-- 7. 用户表
CREATE TABLE `user` (
  `id` bigint NOT NULL COMMENT '主键',
  `name` varchar(32) COLLATE utf8_bin DEFAULT NULL COMMENT '姓名',
  `phone` varchar(11) COLLATE utf8_bin NOT NULL COMMENT '手机号',
  `password` varchar(64) COLLATE utf8_bin DEFAULT NULL COMMENT 'MD5密码',
  `id_number` varchar(18) COLLATE utf8_bin DEFAULT NULL COMMENT '身份证号',
  `sex` int DEFAULT NULL COMMENT '性别 0女 1男',
  `avatar` varchar(500) COLLATE utf8_bin DEFAULT NULL COMMENT '头像',
  `status` int DEFAULT '1' COMMENT '状态: 1为正常, 0为禁用',
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_user_phone` (`phone`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='用户信息';

-- 8. 地址表
CREATE TABLE `address_book` (
  `id` bigint NOT NULL COMMENT '主键',
  `user_id` bigint NOT NULL COMMENT '用户id',
  `consignee` varchar(32) COLLATE utf8_bin NOT NULL COMMENT '收货人',
  `sex` int NOT NULL COMMENT '性别 0女 1男',
  `phone` varchar(11) COLLATE utf8_bin NOT NULL COMMENT '手机号',
  `detail` varchar(200) COLLATE utf8_bin NOT NULL COMMENT '详细地址',
  `label` varchar(100) COLLATE utf8_bin DEFAULT NULL COMMENT '标签',
  `is_default` int DEFAULT '0' COMMENT '默认 0 否 1是',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='地址';

-- 9. 购物车表
CREATE TABLE `shopping_cart` (
  `id` bigint NOT NULL COMMENT '主键',
  `name` varchar(32) COLLATE utf8_bin DEFAULT NULL COMMENT '名称',
  `image` varchar(300) COLLATE utf8_bin DEFAULT NULL COMMENT '图片',
  `user_id` bigint NOT NULL COMMENT '用户id',
  `dish_id` bigint DEFAULT NULL COMMENT '菜品id',
  `setmeal_id` bigint DEFAULT NULL COMMENT '套餐id',
  `dish_flavor_id` bigint DEFAULT NULL COMMENT '口味id',
  `number` int NOT NULL DEFAULT '1' COMMENT '数量',
  `amount` decimal(8,2) NOT NULL COMMENT '金额',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='购物车';

-- 10. 订单表
CREATE TABLE `orders` (
  `id` bigint NOT NULL COMMENT '主键',
  `number` varchar(50) COLLATE utf8_bin NOT NULL COMMENT '订单号',
  `status` int NOT NULL DEFAULT '1' COMMENT '订单状态 1待付款 2待派送 3已派送 4已完成 5已取消',
  `user_id` bigint NOT NULL COMMENT '用户id',
  `address_book_id` bigint NOT NULL COMMENT '地址id',
  `order_time` datetime NOT NULL COMMENT '下单时间',
  `checkout_time` datetime NOT NULL COMMENT '结账时间',
  `pay_method` int NOT NULL DEFAULT '1' COMMENT '支付方式 1微信 2支付宝',
  `amount` decimal(8,2) NOT NULL COMMENT '实收金额',
  `remark` varchar(100) COLLATE utf8_bin DEFAULT NULL COMMENT '备注',
  `phone` varchar(11) COLLATE utf8_bin DEFAULT NULL COMMENT '手机号',
  `address` varchar(200) COLLATE utf8_bin DEFAULT NULL COMMENT '地址',
  `consignee` varchar(32) COLLATE utf8_bin DEFAULT NULL COMMENT '收货人',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='订单';

-- 11. 订单明细表
CREATE TABLE `order_detail` (
  `id` bigint NOT NULL COMMENT '主键',
  `name` varchar(32) COLLATE utf8_bin DEFAULT NULL COMMENT '名字',
  `image` varchar(300) COLLATE utf8_bin DEFAULT NULL COMMENT '图片',
  `order_id` bigint NOT NULL COMMENT '订单id',
  `dish_id` bigint DEFAULT NULL COMMENT '菜品id',
  `setmeal_id` bigint DEFAULT NULL COMMENT '套餐id',
  `dish_flavor_id` bigint DEFAULT NULL COMMENT '口味id',
  `number` int NOT NULL DEFAULT '1' COMMENT '数量',
  `amount` decimal(8,2) NOT NULL COMMENT '金额',
  `remark` varchar(255) COLLATE utf8_bin DEFAULT NULL COMMENT '备注',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='订单明细';

-- ===================== 初始数据 =====================
-- admin 账号: 用户名 admin, 密码 123456 (MD5加密后: e10adc3949ba59abbe56e057f20f883e)
INSERT INTO `employee` (`id`, `name`, `username`, `password`, `phone`, `sex`, `id_number`, `status`, `create_time`, `update_time`, `create_user`, `update_user`)
VALUES (1, '管理员', 'admin', 'e10adc3949ba59abbe56e057f20f883e', '13812345678', '1', '110101199001011234', 1, '2022-01-01 00:00:00', '2022-01-01 00:00:00', 1, 1);

-- 分类初始数据
INSERT INTO `category` (`id`, `type`, `name`, `sort`, `create_time`, `update_time`, `create_user`, `update_user`) VALUES
(1, 1, '主食类', 1, '2022-01-01 00:00:00', '2022-01-01 00:00:00', 1, 1),
(2, 1, '荤菜类', 2, '2022-01-01 00:00:00', '2022-01-01 00:00:00', 1, 1),
(3, 1, '素菜类', 3, '2022-01-01 00:00:00', '2022-01-01 00:00:00', 1, 1),
(4, 1, '汤类', 4, '2022-01-01 00:00:00', '2022-01-01 00:00:00', 1, 1),
(5, 2, '商务套餐', 1, '2022-01-01 00:00:00', '2022-01-01 00:00:00', 1, 1),
(6, 2, '儿童套餐', 2, '2022-01-01 00:00:00', '2022-01-01 00:00:00', 1, 1);

-- 菜品初始数据
INSERT INTO `dish` (`id`, `name`, `category_id`, `price`, `code`, `image`, `description`, `status`, `sort`, `create_time`, `update_time`, `create_user`, `update_user`) VALUES
(1, '米饭', 1, 2.00, '111', 'https://example.com/rice.jpg', '热腾腾的米饭', 1, 1, '2022-01-01 00:00:00', '2022-01-01 00:00:00', 1, 1),
(2, '红烧肉', 2, 38.00, '222', 'https://example.com/meat.jpg', '经典红烧肉', 1, 1, '2022-01-01 00:00:00', '2022-01-01 00:00:00', 1, 1),
(3, '宫保鸡丁', 2, 28.00, '333', 'https://example.com/chicken.jpg', '宫保鸡丁', 1, 2, '2022-01-01 00:00:00', '2022-01-01 00:00:00', 1, 1),
(4, '鱼香肉丝', 2, 26.00, '444', 'https://example.com/fish.jpg', '鱼香肉丝', 1, 3, '2022-01-01 00:00:00', '2022-01-01 00:00:00', 1, 1),
(5, '炒青菜', 3, 16.00, '555', 'https://example.com/veg.jpg', '清炒时蔬', 1, 1, '2022-01-01 00:00:00', '2022-01-01 00:00:00', 1, 1),
(6, '番茄蛋汤', 4, 12.00, '666', 'https://example.com/soup.jpg', '番茄蛋花汤', 1, 1, '2022-01-01 00:00:00', '2022-01-01 00:00:00', 1, 1);

-- 菜品口味初始数据
INSERT INTO `dish_flavor` (`id`, `dish_id`, `name`, `value`, `create_time`, `update_time`, `create_user`, `update_user`) VALUES
(1, 2, '甜度', '["无糖","少糖","正常"]', '2022-01-01 00:00:00', '2022-01-01 00:00:00', 1, 1),
(2, 2, '辣度', '["不辣","微辣","中辣","重辣"]', '2022-01-01 00:00:00', '2022-01-01 00:00:00', 1, 1),
(3, 3, '辣度', '["不辣","微辣","中辣","重辣"]', '2022-01-01 00:00:00', '2022-01-01 00:00:00', 1, 1),
(4, 4, '辣度', '["不辣","微辣","中辣","重辣"]', '2022-01-01 00:00:00', '2022-01-01 00:00:00', 1, 1);

-- 套餐初始数据
INSERT INTO `setmeal` (`id`, `category_id`, `name`, `price`, `code`, `image`, `description`, `status`, `create_time`, `update_time`, `create_user`, `update_user`) VALUES
(1, 5, '商务套餐A', 30.00, 'S001', 'https://example.com/setmeal1.jpg', '米饭+红烧肉+汤', 1, '2022-01-01 00:00:00', '2022-01-01 00:00:00', 1, 1),
(2, 5, '商务套餐B', 35.00, 'S002', 'https://example.com/setmeal2.jpg', '米饭+宫保鸡丁+汤', 1, '2022-01-01 00:00:00', '2022-01-01 00:00:00', 1, 1),
(3, 6, '儿童套餐', 20.00, 'S003', 'https://example.com/setmeal3.jpg', '米饭+炒青菜+汤', 1, '2022-01-01 00:00:00', '2022-01-01 00:00:00', 1, 1);

-- 套餐菜品关系初始数据
INSERT INTO `setmeal_dish` (`id`, `setmeal_id`, `dish_id`, `name`, `price`, `copies`, `sort`, `create_time`, `update_time`, `create_user`, `update_user`) VALUES
(1, 1, 1, '米饭', 2.00, 1, 1, '2022-01-01 00:00:00', '2022-01-01 00:00:00', 1, 1),
(2, 1, 2, '红烧肉', 38.00, 1, 2, '2022-01-01 00:00:00', '2022-01-01 00:00:00', 1, 1),
(3, 1, 6, '番茄蛋汤', 12.00, 1, 3, '2022-01-01 00:00:00', '2022-01-01 00:00:00', 1, 1),
(4, 2, 1, '米饭', 2.00, 1, 1, '2022-01-01 00:00:00', '2022-01-01 00:00:00', 1, 1),
(5, 2, 3, '宫保鸡丁', 28.00, 1, 2, '2022-01-01 00:00:00', '2022-01-01 00:00:00', 1, 1),
(6, 2, 6, '番茄蛋汤', 12.00, 1, 3, '2022-01-01 00:00:00', '2022-01-01 00:00:00', 1, 1),
(7, 3, 1, '米饭', 2.00, 1, 1, '2022-01-01 00:00:00', '2022-01-01 00:00:00', 1, 1),
(8, 3, 5, '炒青菜', 16.00, 1, 2, '2022-01-01 00:00:00', '2022-01-01 00:00:00', 1, 1),
(9, 3, 6, '番茄蛋汤', 12.00, 1, 3, '2022-01-01 00:00:00', '2022-01-01 00:00:00', 1, 1);