# 项目规则

## 自建服务配置规范

### 1. 镜像版本
- **禁止使用 `latest` 标签**
- 必须使用固定的 tag 版本号，尽量使用最新的稳定版本

### 2. 环境变量文件
- 服务配置通过 `.env.{service}` 读取，模板为 `.env.{service}.template`
- 全局配置在 `.env` 中定义

### 3. 新增服务
- 若有动态配置参数，需创建 `.env.{service}` 和 `.env.{service}.template`
- 更新 `Makefile`：`.PHONY` 目标、`init` 依赖、模板复制规则、`up`/`down`/`logs` 的 env-file 参数、服务特有命令

### 4. 默认值
- 使用默认值的配置不需要写出，只设置非默认值

### 5. 数据库
- 服务支持时优先使用 `postgres` 作为存储

### 6. Traefik 路由
- 路由格式：`{servicename}.${DOMAIN}`
- 必须配置的 labels：`traefik.enable=true`、路由规则 `Host(\`{servicename}.${DOMAIN}\`)`、entrypoints=https、tls=true、loadbalancer port

### 7. 注释语言
- compose.yaml、Makefile、.env 文件及模板中的注释必须使用英文

## Lint & Typecheck
- 代码变更后如适用需运行 lint/typecheck

## Git
- 未经明确要求不得 commit
- 未经明确要求不得 push
