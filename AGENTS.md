# Global workflow preferences
When the user asks for "Codex 规划 / review + Claude Code 执行", use the `$codex-claude-delegate` skill.

Never call `claude -p` directly. Use the global wrapper:

```bash

codex-claude-exec .agent/claude-task.md

```

# Project Instructions

本文件用于配置 Codex / AI coding assistant 在本项目中的默认行为、工具约定、编码规范和验收标准。

---

## General

- 默认使用中文沟通，代码、命令、错误信息保持原文。
- 优先做小而清晰的改动，不要无关重构。
- 保持现有项目风格，先阅读已有代码、目录结构、命名方式和配置文件。
- 不要随意引入新依赖；确实需要时，先说明原因、替代方案和影响。
- 不要自动 commit、push、merge、rebase，除非用户明确要求。
- 修改前后关注 `git diff`，避免误改无关文件。
- 不要修改 secrets、环境变量、证书、密钥、生产配置等敏感文件。
- 不要删除锁文件，例如 `pnpm-lock.yaml`、`uv.lock`，除非用户明确要求。

---

## Main Tools

### Frontend

前端项目主要使用：

- Node.js
- nvm / `.nvmrc`
- pnpm
- `package.json`
- `pnpm-lock.yaml`
- Vue 3
- Vite
- TypeScript，如果项目已启用
- `src/` 作为主要源码目录

典型结构：

```text
my-node-project/
  .nvmrc
  package.json
  pnpm-lock.yaml
  src/
```

### Python

Python 项目主要使用：

- Python 3.12
- uv
- `.python-version`
- `pyproject.toml`
- `uv.lock`
- `.venv/`
- `src/`
- `tests/`

典型结构：

```text
my-python-project/
  .python-version
  pyproject.toml
  uv.lock
  .venv/
  src/
  tests/
```

---

## Frontend Project Rules

### Environment

进入前端项目后，优先使用 `.nvmrc` 指定的 Node.js 版本：

```bash
nvm use
```

安装依赖使用：

```bash
pnpm install
```

不要改用 `npm install`、`yarn install` 或生成其他 lockfile，除非用户明确要求。

### Common Commands

先查看 `package.json` 中已有 scripts，再运行命令：

```bash
cat package.json
```

常见命令：

```bash
pnpm dev
pnpm build
pnpm preview
pnpm lint
pnpm test
pnpm typecheck
```

如果某个 script 不存在，不要臆造；说明项目中没有对应 script，并建议补充。

### Vue 3 + Vite Rules

- 优先使用 Vue 3 Composition API。
- 组件保持小而清晰。
- 复杂业务逻辑不要堆在 `.vue` 文件里，优先抽到：
  - `composables/`
  - `utils/`
  - `services/`
  - `stores/`
- UI 组件负责展示，业务逻辑尽量下沉到纯函数或 composable。
- API 请求、`localStorage`、路由跳转、DOM 操作等副作用集中管理。
- 表单、接口响应、用户输入要做明确校验。
- 注意 loading、empty、error 状态。
- 注意可访问性，例如按钮语义、label、键盘操作、aria 属性。
- 不要为了一个简单需求引入大型状态管理或工具库。
- 如果项目已有 Pinia、Vue Router、Axios、UnoCSS、Tailwind、ESLint、Prettier 等配置，优先遵循现有配置。

### TypeScript Rules

如果项目使用 TypeScript：

- 尽量避免 `any`。
- 优先定义清晰的 `interface` / `type`。
- API 响应类型、组件 props、emit、表单数据应有类型。
- 不要用类型断言掩盖真实问题。
- 复杂类型不要炫技，优先可读性。
- 公共函数应有明确输入输出类型。

---

## Python Project Rules

### Initialization

新 Python 项目初始化方式：

```bash
uv init
uv python pin 3.12
uv add requests
uv run python main.py
```

已有项目优先使用：

```bash
uv sync
```

添加依赖使用：

```bash
uv add package-name
```

添加开发依赖使用：

```bash
uv add --dev package-name
```

运行 Python 文件使用：

```bash
uv run python main.py
```

运行测试时，优先查看 `pyproject.toml` 中是否已有配置。常见命令：

```bash
uv run pytest
```

如果项目没有配置 pytest 或测试命令，不要假设已经存在，先说明并建议补充。

### Python Rules

- 优先写小函数、纯函数。
- 业务逻辑与 IO 分离。
- 文件读写、网络请求、数据库访问、环境变量读取等副作用放在边界层。
- 核心计算逻辑应方便单元测试。
- 函数参数和返回值应尽量明确。
- 使用类型标注。
- 避免可变默认参数。
- 避免在函数内部修改传入参数，除非函数名和文档明确说明。
- 错误处理要明确，不要裸 `except`。
- 不要吞异常；需要捕获时，应保留上下文。
- 配置值不要散落在业务代码中，应集中管理。
- 不要把 `.venv/` 当作源码修改对象。
- 不要手动编辑 `uv.lock`，依赖变化应通过 `uv` 命令完成。

---

## Coding Principles

### Core Principles

- 代码要优雅、简洁、可读、可维护。
- 多写纯函数，少写副作用。
- 业务逻辑优先拆成可测试的独立函数。
- 函数命名要表达意图，避免模糊缩写。
- 避免过度抽象，但重复逻辑应适当抽取。
- 优先使用显式参数和返回值，减少对全局状态的依赖。
- 避免隐藏副作用，例如在普通函数里偷偷修改外部变量、读写文件、发请求、改 DOM。
- 副作用应尽量集中在边界层，例如入口函数、事件处理器、API 调用层、数据库访问层。
- 数据转换、校验、计算、格式化逻辑应尽量写成纯函数。
- 错误处理要清晰，不要吞异常。
- 日志不要输出 token、password、secret、个人隐私信息。

### Pure Function Preference

优先写这样的代码：

```ts
function calculateTotal(items: Item[]): number {
  return items.reduce((sum, item) => sum + item.price * item.quantity, 0)
}
```

避免写这样的代码：

```ts
let total = 0

function calculateTotal(items: Item[]) {
  items.forEach(item => {
    total += item.price * item.quantity
  })
}
```

Python 示例：

```python
from dataclasses import dataclass


@dataclass(frozen=True)
class Item:
    price: float
    quantity: int


def calculate_total(items: list[Item]) -> float:
    return sum(item.price * item.quantity for item in items)
```

避免写：

```python
total = 0


def calculate_total(items):
    global total
    for item in items:
        total += item["price"] * item["quantity"]
```

原则：

- 相同输入应得到相同输出。
- 函数内部不要依赖不可控外部状态。
- 函数内部不要修改传入参数。
- 数据处理逻辑和副作用逻辑分离。
- 复杂流程拆成多个小函数组合。

---

## Architecture Preference

推荐分层思路：

```text
UI / Handler Layer
  -> 处理展示、交互、loading、error 等状态

Service / Adapter Layer
  -> 处理 API、文件、数据库、本地存储等外部依赖

Core Logic Layer
  -> 纯函数
  -> 数据计算
  -> 数据转换
  -> 校验逻辑
  -> 可单元测试
```

原则：

- 核心业务逻辑放在纯函数中。
- 副作用放在边界模块中。
- 数据转换逻辑独立出来，方便测试。
- API 层只负责请求和响应适配，不承载复杂业务逻辑。
- UI 层只负责展示、交互和状态绑定。
- 配置、常量、类型定义应集中放置。
- 测试优先覆盖纯函数和核心业务逻辑。

---

## Dependency Rules

### Frontend

- 使用 `pnpm` 管理依赖。
- 不要生成 `package-lock.json` 或 `yarn.lock`。
- 添加依赖前先检查项目是否已有类似工具。
- 添加依赖使用：

```bash
pnpm add package-name
```

开发依赖使用：

```bash
pnpm add -D package-name
```

### Python

- 使用 `uv` 管理依赖。
- 不要用 `pip install` 直接改环境，除非用户明确要求。
- 添加依赖使用：

```bash
uv add package-name
```

开发依赖使用：

```bash
uv add --dev package-name
```

---

## Testing and Verification

修改代码后，根据项目类型优先运行相关检查。

前端项目优先尝试：

```bash
pnpm lint
pnpm typecheck
pnpm test
pnpm build
```

Python 项目优先尝试：

```bash
uv run pytest
```

如果命令不存在或环境不完整，需要说明：

- 尝试运行了什么命令。
- 失败原因是什么。
- 用户可以在本地运行什么命令继续验证。

不要假装测试通过。

---

## Done Criteria

完成任务时，需要说明：

- 修改了哪些文件。
- 为什么这样改。
- 是否引入了新依赖。
- 运行了哪些检查命令。
- 哪些检查通过，哪些没有运行或失败。
- 是否还有需要用户确认的风险点。
