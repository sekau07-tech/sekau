# 驼铃跨境物流 / Túımet Logistics — 三端共享全栈原型

包含共享 REST API + SQLite 数据库、PostgreSQL 迁移参考、统一双语前端（用户端 `/`、网页管理端 `/admin`、手机快递员端 `/courier`）和端到端集成测试。

## 目录结构

```text
tuimet_fullstack/
├── backend/
│   ├── migrations/
│   │   ├── 001_init_sqlite.sql     # 本地运行 SQLite migration
│   │   └── 001_init_postgres.sql   # 生产参考 PostgreSQL migration
│   ├── db.py                       # 数据库连接、migration、审计日志与轨迹写入
│   ├── auth.py                     # PBKDF2-HMAC-SHA256 密码哈希 + HMAC 签名 token
│   ├── state_machine.py            # 统一 9+1 订单状态机与角色跳转校验
│   ├── pricing.py                  # 基于数据库 quote_rules 的后端报价计算
│   ├── seed.py                     # 幂等初始化演示角色、账号、规则、仓库与运单
│   └── server.py                   # 零依赖 HTTP REST API 与 SPA 路由服务
├── frontend/
│   └── index.html                  # 统一三端前端（支持 /、/admin、/courier）
├── tests/
│   └── test_api.py                 # 8 组端到端集成测试
├── .env.example
└── README.md
```

## 快速启动（需要 Python 3.11+，零第三方依赖）

```bash
cp .env.example .env
# 默认自动执行 migration 与幂等 seed 并监听 http://127.0.0.1:8080
python3 backend/server.py
```

访问入口：
- 用户端：`http://127.0.0.1:8080/`
- 网页管理端：`http://127.0.0.1:8080/admin`
- 手机快递员端：`http://127.0.0.1:8080/courier`
- 健康检查：`http://127.0.0.1:8080/api/health`

## 演示账号

| 角色 | 邮箱 | 密码 | 说明 |
| --- | --- | --- | --- |
| 用户 / 商家 | `user@tuimet.demo` | `User123!` | 专属客户号 `TM-849201` |
| 用户 / 商家 2 | `merchant2@tuimet.demo` | `User123!` | 用于验证订单所有权隔离 |
| 管理员 | `admin@tuimet.demo` | `Admin123!` | 全量管理、分配、规则与日志 |
| 快递员 1 | `courier@tuimet.demo` | `Courier123!` | 仅可操作分配给自己的任务 |
| 快递员 2 | `courier2@tuimet.demo` | `Courier123!` | 备用派送员 |

## 运行端到端集成测试

```bash
python3 tests/test_api.py
```

## 状态机

```text
created → warehouse_received → export_customs → cross_border
  → import_customs → destination_warehouse → assigned_courier
  → out_for_delivery → delivered
```
任意非终态节点支持转入 `exception` 并从异常恢复。所有非法状态跳转均由服务端拒绝（HTTP `400`）。

## 说明

- 当前报价、汇率（演示 `1 CNY = 68.50 KZT`）和仓库地址均为演示配置，可在管理端实时修改。
- 本地 SQLite 数据库结构与 `backend/migrations/001_init_postgres.sql` 一一对应，便于后续迁移到 PostgreSQL。
- 不要自动部署上线；生产部署前请务必替换 `.env` 中的 `TUIMET_TOKEN_SECRET`。
