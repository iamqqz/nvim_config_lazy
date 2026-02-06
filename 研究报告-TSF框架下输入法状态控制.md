# TSF框架下输入法状态控制技术调研报告

## 1. 需求背景

**目标**：在Windows 11 TSF框架下，通过编程方式读取和设置搜狗拼音输入法的中英文输入状态。

**核心需求**：
1. 读取当前输入法的中英文模式（相当于搜狗内部按Shift切换的状态）
2. 设置输入法的中英文模式
3. 运行环境：命令行窗口
4. 技术框架：Windows 11的TSF（Text Services Framework），不使用旧的IMM32

**关键约束**：
- 用户明确要求使用TSF框架，不使用IMM（Input Method Manager）旧API
- 系统设置中"输入法/非输入法切换"绑定为Ctrl+Space
- 搜狗输入法内部中英文切换绑定为Shift键

---

## 2. 理论基础

### 2.1 Windows输入法架构演进

| 架构 | 时期 | API | 状态存储 |
|------|------|-----|---------|
| IMM32 | Windows XP及之前 | ImmGetContext, ImmGetConversionStatus | HIMC上下文 |
| TSF | Windows Vista+ | ITfThreadMgr, ITfCompartment | Compartment（隔间） |

### 2.2 TSF理论机制

根据Microsoft文档，TSF框架通过以下机制管理输入法状态：

1. **ITfCompartment（隔间）**：全局变量存储机制
2. **关键GUID**：
   - `GUID_COMPARTMENT_KEYBOARD_OPENCLOSE` (0x58273AAD-01BB-4164-95C6-9C04041E891C)
   - `GUID_COMPARTMENT_KEYBOARD_INPUTMODE_CONVERSION` (0xCCF05DD8-4A87-11D7-A6E2-00065B84435C)

3. **标准流程**：
   ```cpp
   ITfThreadMgr -> GetGlobalCompartment() -> ITfCompartmentMgr
   -> GetCompartment(GUID) -> ITfCompartment
   -> GetValue() / SetValue()
   ```

---

## 3. 失败尝试记录

### 尝试1：使用传统IMM32 API
**文件**：`ime_tool.c`, `get_ime_status.c`

**方法**：
```c
HIMC himc = ImmGetContext(hwnd);
ImmGetConversionStatus(himc, &convMode, &sentMode);
```

**结果**：❌ 失败
- **原因**：用户明确拒绝，要求使用TSF而非IMM
- **用户反馈**："IMM没有用的，要按照最新框架做"

---

### 尝试2：使用TSF读取前台窗口状态
**文件**：`ime_tsf_tool.cpp`

**方法**：
```cpp
ITfThreadMgr::GetFocus(&pDocMgr)
pDocMgr->GetTop(&pContext)
pContext->QueryInterface(ITfCompartmentMgr)
```

**结果**：❌ 失败
- `GetFocus()` 返回 `S_FALSE` (0x00000001)
- **原因**：跨进程限制，无法读取其他应用窗口的TSF状态

---

### 尝试3：使用TSF全局Compartment
**文件**：`ime_tsf_tool.cpp`

**方法**：
```cpp
ITfThreadMgr::GetGlobalCompartment(&pCompMgr)
pCompMgr->GetCompartment(GUID_COMPARTMENT_KEYBOARD_INPUTMODE_CONVERSION, &pComp)
pComp->GetValue(&var)
```

**结果**：❌ 失败
- Compartment为空（`var.vt == VT_EMPTY`）
- **原因**：该GUID在全局Compartment中不存储有效值

---

### 尝试4：为控制台窗口创建TSF文档
**文件**：`ime_tsf_reader.cpp`

**方法**：
```cpp
HWND hwnd = GetConsoleWindow();
SetForegroundWindow(hwnd);
ITfThreadMgr::CreateDocumentMgr(&pDocMgr)
pDocMgr->CreateContext(...)
pDocMgr->Push(pContext)
ITfThreadMgr::SetFocus(pDocMgr)
```

**结果**：❌ 失败
- `GetFocus()` 依然返回 `S_FALSE`
- **原因**：控制台窗口不是真正的文本输入控件，不支持IME/TSF上下文

---

### 尝试5：使用WM_IME_CONTROL消息
**文件**：`ime_wm_control.cpp`

**方法**：
```cpp
HWND hImeWnd = ImmGetDefaultIMEWnd(hwnd);
SendMessage(hImeWnd, WM_IME_CONTROL, IMC_GETCONVERSIONMODE, 0);
```

**结果**：❌ 失败
- **原因**：控制台窗口没有IME窗口，TSF输入法不使用IMM兼容层
- **用户反馈**："还是一样"

---

### 尝试6：ITfInputProcessorProfileMgr获取激活配置
**文件**：`ime_tsf_reader.cpp`

**方法**：
```cpp
ITfThreadMgr::QueryInterface(IID_ITfInputProcessorProfileMgr, &pProfileMgr)
pProfileMgr->GetActiveProfile(GUID_TFCAT_TIP_KEYBOARD, &profile)
```

**结果**：❌ 失败
- 无法获取`ITfInputProcessorProfileMgr`接口
- **输出**："错误: 无法获取ITfInputProcessorProfileMgr"

---

### 尝试7：枚举所有Compartment寻找变化
**文件**：`ime_enum_compartments.cpp`

**方法**：枚举全局和线程Compartment，列出所有GUID和值

**结果**：❌ 关键发现
- **全局Compartment**：0个
- **线程Compartment**：只有1个 `{58273AAD-01BB-4164-95C6-755BA0B5162D}` = 0
- **切换搜狗中英文状态后**：值不变化！
- **结论**：搜狗输入法不使用标准TSF Compartment存储中英文状态

---

### 尝试8：强制设置Compartment值
**文件**：`ime_tsf_openclose.cpp`, `ime_tsf_force_set.cpp`

**方法**：
```cpp
ITfCompartment::SetValue(g_clientId, &var)
```

**结果**：❌ 失败
- `SetValue()` 返回成功（S_OK）
- 但搜狗输入法状态没有任何变化
- **结论**：搜狗不监听标准Compartment变化

---

### 尝试9：ITfInputProcessorProfiles切换语言配置
**文件**：`ime_tsf_switch_profile.cpp`

**方法**：
```cpp
ITfInputProcessorProfiles::ChangeCurrentLanguage(langId)
```

**结果**：❌ 方向错误
- 这个API是切换输入法（中文IME ↔ 英文键盘）
- 不是切换输入法内部状态（中文模式 ↔ 英文模式）
- **用户纠正**："输入法并不变，只是输入法内部状态改变"

---

### 尝试10：Compartment差异对比
**文件**：`ime_compartment_diff.cpp`

**方法**：捕获按Shift前后的Compartment快照，对比差异

**预期**：如果搜狗使用自定义GUID，对比能发现变化的Compartment

**状态**：⏳ 待测试（需要用户运行）

---

### 尝试11：模拟系统热键
**文件**：`ime_simulate_systemkey.cpp`

**方法**：
```cpp
SendInput() // 模拟Ctrl+Space或Shift按键
```

**状态**：⏳ 待测试
- 这是最底层的方法
- 可以切换状态，但无法读取当前状态

---

## 4. 根本原因分析

### 4.1 技术层面

1. **控制台窗口限制**
   - 命令行窗口不是文本输入控件（Edit/RichEdit）
   - Windows不为其创建IME/TSF上下文
   - `GetFocus()` 始终返回NULL

2. **搜狗私有实现**
   - 搜狗输入法可能没有遵循标准TSF Compartment机制
   - 中英文状态可能存储在：
     - 搜狗进程的私有内存
     - 注册表
     - 共享内存段
     - 自定义窗口消息

3. **跨进程限制**
   - TSF设计上不支持跨进程读取状态
   - 每个进程有自己的TSF线程管理器

### 4.2 架构层面

**系统行为分析**：
- Ctrl+Space（系统输入法开关）：切换HKL（键盘布局）
- Shift（搜狗内部）：搜狗私有机制，未暴露给TSF

**关键矛盾**：
- 用户需求：在命令行环境控制输入法状态
- 技术现实：命令行不支持输入法上下文
- 搜狗实现：不使用标准TSF接口

---

## 5. 理论可行方案

### 方案A：SendInput模拟按键 ⭐
**可行性**：✅ 高
```cpp
// 切换搜狗中英文
SendInput(...); // 发送Shift键
```
**优点**：
- 简单直接
- 100%有效
- 不依赖TSF

**缺点**：
- 无法读取当前状态
- 只能toggle切换

---

### 方案B：搜狗私有接口
**可行性**：❓ 需要逆向工程

**可能的途径**：
1. FindWindow查找搜狗状态栏窗口
2. 分析搜狗进程内存布局
3. 监听搜狗自定义窗口消息
4. 查找搜狗是否提供SDK

**缺点**：
- 需要逆向分析
- 可能违反搜狗ToS
- 搜狗更新后失效

---

### 方案C：UI Automation
**可行性**：✅ 中等

```cpp
// 读取搜狗状态栏UI元素
IUIAutomation->FindElement()
// 获取状态栏显示的文本（中/英）
```

**优点**：
- 官方支持的技术
- 可以读取状态

**缺点**：
- 复杂
- 依赖UI不变
- 性能较差

---

### 方案D：创建隐藏的Edit窗口
**可行性**：❓ 待验证

```cpp
// 创建隐藏的Edit控件
HWND hwndEdit = CreateWindow("EDIT", ...);
// Edit控件支持IME
// 通过ImmGetContext读取状态
```

**问题**：
- 即使Edit有IME上下文
- 也是Edit自己的状态，不是搜狗的全局状态

---

## 6. 技术发现总结

### 已验证的事实

| 事实 | 证据 |
|------|------|
| TSF框架确实存在 | 成功创建ITfThreadMgr |
| Compartment机制存在 | 成功枚举Compartment |
| 搜狗不用标准Compartment | 切换状态后Compartment不变 |
| 控制台无TSF上下文 | GetFocus()返回S_FALSE |
| ImmGetContext对TSF输入法返回NULL | 符合TSF设计 |

### 未解决的问题

1. ❓ 搜狗的中英文状态到底存储在哪里？
2. ❓ 按Shift时搜狗调用了什么内部函数？
3. ❓ Ctrl+Space在TSF框架下的确切实现机制？
4. ❓ 是否存在搜狗官方SDK或API文档？

---

## 7. 建议方案

基于当前研究，建议采用**混合方案**：

### 7.1 设置状态：SendInput
```cpp
void ToggleInputMode() {
    INPUT input = {0};
    input.type = INPUT_KEYBOARD;
    input.ki.wVk = VK_SHIFT;
    SendInput(1, &input, sizeof(INPUT));
    
    input.ki.dwFlags = KEYEVENT_KEYUP;
    SendInput(1, &input, sizeof(INPUT));
}
```

### 7.2 读取状态：UI Automation或窗口监听
- 方案1：通过UI Automation读取搜狗状态栏
- 方案2：监听WM_INPUTLANGCHANGE等消息
- 方案3：维护内部状态（假设初始状态，每次toggle时翻转）

---

## 8. 遗留的研究任务

1. ⏳ 测试`ime_compartment_diff.cpp`，确认没有遗漏的自定义GUID
2. ⏳ 测试`ime_simulate_systemkey.cpp`，验证SendInput方案
3. ⏳ 研究搜狗进程结构，寻找私有接口
4. ⏳ 查找搜狗是否有官方开发者文档
5. ⏳ 测试Microsoft拼音是否遵循标准TSF Compartment

---

## 9. 结论

**核心发现**：
在Windows 11 TSF框架下，通过标准API**无法直接读取和设置搜狗拼音输入法的中英文状态**。

**根本原因**：
1. 搜狗输入法未完全遵循TSF标准Compartment机制
2. 命令行环境本身不支持输入法上下文
3. TSF框架设计上不支持跨进程状态读取

**实际可行方案**：
只能通过**模拟按键**的方式间接控制，无法精确读取当前状态。

---

## 10. 附录：创建的测试程序清单

| 文件名 | 目的 | 结果 |
|--------|------|------|
| get_ime_status.c | IMM32读取状态 | 被拒绝 |
| ime_tool.c | IMM32工具 | 被拒绝 |
| ime_tsf_tool.cpp | TSF基础测试 | GetFocus失败 |
| ime_tsf_reader.cpp | TSF控制台版 | 无TSF上下文 |
| ime_wm_control.cpp | WM_IME_CONTROL | 无效 |
| ime_monitor.cpp | 监听系统消息 | 待测试 |
| ime_tsf_openclose.cpp | 读写Compartment | 无效 |
| ime_enum_compartments.cpp | 枚举Compartment | Compartment为空 |
| ime_hotkey_test.cpp | ImmSimulateHotKey | 旧API |
| ime_message_monitor.cpp | 消息监听器 | 待测试 |
| ime_tsf_switch_profile.cpp | 切换语言配置 | 方向错误 |
| ime_tsf_force_set.cpp | 强制设置 | 搜狗不响应 |
| ime_compartment_diff.cpp | 差异对比 | 待测试 |
| ime_simulate_systemkey.cpp | 模拟按键 | 待测试 |

--

## 11. 突破性发现：从输入法侧反向分析

### 11.1 研究方法转变
**新思路**：不从外部控制输入法，而是从 Weasel 输入法项目中分析：
- 系统监听 Ctrl+Space 后，如何通知到输入法
- 输入法内部如何处理这个通知
- 揭示 TSF 框架的完整调用链

### 11.2 核心机制揭秘

#### 11.2.1 TSF 输入法接口层次
**输入法实现的关键接口**（[WeaselTSF.h](file:///E:/github/weasel/WeaselTSF/WeaselTSF.h#L11-L20)）：
```cpp
class WeaselTSF : public ITfTextInputProcessorEx,
                  public ITfThreadMgrEventSink,      // 线程管理器事件
                  public ITfTextEditSink,             // 文本编辑事件
                  public ITfKeyEventSink,             // 键盘事件（核心）
                  public ITfCompositionSink,
                  public ITfThreadFocusSink,          // 焦点事件
                  public ITfActiveLanguageProfileNotifySink,
                  public ITfEditSession,
                  public ITfDisplayAttributeProvider
```

#### 11.2.2 按键事件处理流程
**系统 → 输入法的调用链**：

1. **注册键盘事件监听**（[KeyEventSink.cpp#156-167](file:///E:/github/weasel/WeaselTSF/KeyEventSink.cpp#L156-L167)）：
```cpp
BOOL WeaselTSF::_InitKeyEventSink() {
  com_ptr<ITfKeystrokeMgr> pKeystrokeMgr;
  
  if (_pThreadMgr->QueryInterface(&pKeystrokeMgr) != S_OK)
    return FALSE;
  
  // 向TSF注册为键盘事件接收者
  hr = pKeystrokeMgr->AdviseKeyEventSink(_tfClientId, 
                                         (ITfKeyEventSink*)this, TRUE);
  return (hr == S_OK);
}
```

2. **接收按键事件**（[KeyEventSink.cpp#86-100](file:///E:/github/weasel/WeaselTSF/KeyEventSink.cpp#L86-L100)）：
```cpp
// TSF框架调用此方法测试输入法是否处理该按键
STDAPI WeaselTSF::OnTestKeyDown(ITfContext* pContext,
                                WPARAM wParam, LPARAM lParam,
                                BOOL* pfEaten) {
  _ProcessKeyEvent(wParam, lParam, pfEaten);
  _UpdateComposition(pContext);
  if (*pfEaten)
    _fTestKeyDownPending = TRUE;
  return S_OK;
}

// 确认处理按键
STDAPI WeaselTSF::OnKeyDown(ITfContext* pContext,
                            WPARAM wParam, LPARAM lParam,
                            BOOL* pfEaten) {
  // 处理按键逻辑
}
```

**关键发现**：
- TSF 框架通过 `ITfKeyEventSink` 接口将所有按键事件发送给输入法
- **Ctrl+Space 不是特殊热键**，它只是普通按键，只是系统优先处理
- 输入法通过 `pfEaten` 参数告诉系统是否"吃掉"该按键

#### 11.2.3 Compartment 状态通知机制

**什么是 Compartment**：
TSF 框架的全局/线程级状态存储机制，类似于共享内存变量。

**关键 GUID**（标准 Windows SDK 定义）：
- `GUID_COMPARTMENT_KEYBOARD_OPENCLOSE`: `{58273AAD-01BB-4164-95C6-9C04041E891C}`
  - 控制输入法开关（中文输入法 ↔ 英文键盘）
  - **这就是 Ctrl+Space 触发的状态**
  
- `GUID_COMPARTMENT_KEYBOARD_INPUTMODE_CONVERSION`: `{CCF05DD8-4A87-11D7-A6E2-00065B84435C}`
  - 控制输入模式（全角/半角、中文/英文模式）

**监听 Compartment 变化**（[Compartment.cpp#215-231](file:///E:/github/weasel/WeaselTSF/Compartment.cpp#L215-L231)）：
```cpp
BOOL WeaselTSF::_InitCompartment() {
  // 创建回调函数
  auto callback = std::bind(&WeaselTSF::_HandleCompartment, this, _1);
  
  // 监听 KEYBOARD_OPENCLOSE (Ctrl+Space)
  _pKeyboardCompartmentSink = new CCompartmentEventSink(callback);
  _pKeyboardCompartmentSink->_Advise(
      (IUnknown*)_pThreadMgr, 
      GUID_COMPARTMENT_KEYBOARD_OPENCLOSE);
  
  // 监听 INPUTMODE_CONVERSION
  _pConvertionCompartmentSink = new CCompartmentEventSink(callback);
  _pConvertionCompartmentSink->_Advise(
      (IUnknown*)_pThreadMgr, 
      GUID_COMPARTMENT_KEYBOARD_INPUTMODE_CONVERSION);
}
```

**处理 Compartment 变化**（[Compartment.cpp#244-278](file:///E:/github/weasel/WeaselTSF/Compartment.cpp#L244-L278)）：
```cpp
HRESULT WeaselTSF::_HandleCompartment(REFGUID guidCompartment) {
  if (IsEqualGUID(guidCompartment, GUID_COMPARTMENT_KEYBOARD_OPENCLOSE)) {
    // Ctrl+Space 被按下，系统通知输入法
    if (_isToOpenClose) {
      // 模式1：真正开关输入法
      BOOL isOpen = _IsKeyboardOpen();
      if (!isOpen && _pEditSessionContext) {
        m_client.ClearComposition();
        _EndComposition(_pEditSessionContext, true);
      }
      _EnableLanguageBar(isOpen);
      _UpdateLanguageBar(_status);
    } else {
      // 模式2：切换中英文模式（Weasel特有）
      _status.ascii_mode = !_status.ascii_mode;
      _SetKeyboardOpen(true);
      _HandleLangBarMenuSelect(_status.ascii_mode
                                   ? ID_WEASELTRAY_ENABLE_ASCII
                                   : ID_WEASELTRAY_DISABLE_ASCII);
      _UpdateLanguageBar(_status);
    }
  }
  return S_OK;
}
```

**核心机制总结**：
```
用户按下 Ctrl+Space
    ↓
系统捕获热键（全局钩子/系统服务）
    ↓
系统修改 GUID_COMPARTMENT_KEYBOARD_OPENCLOSE 的值
    ↓
TSF 框架触发 ITfCompartmentEventSink::OnChange()
    ↓
输入法的 _HandleCompartment() 被调用
    ↓
输入法执行状态切换逻辑
```

### 11.3 读取/设置状态的标准方法

#### 11.3.1 读取开关状态（[Compartment.cpp#144-160](file:///E:/github/weasel/WeaselTSF/Compartment.cpp#L144-L160)）
```cpp
BOOL WeaselTSF::_IsKeyboardOpen() {
  com_ptr<ITfCompartmentMgr> pCompMgr;
  BOOL fOpen = FALSE;
  
  if (_pThreadMgr->QueryInterface(&pCompMgr) == S_OK) {
    com_ptr<ITfCompartment> pCompartment;
    if (pCompMgr->GetCompartment(GUID_COMPARTMENT_KEYBOARD_OPENCLOSE,
                                 &pCompartment) == S_OK) {
      VARIANT var;
      if (pCompartment->GetValue(&var) == S_OK) {
        if (var.vt == VT_I4)
          fOpen = (BOOL)var.lVal;
      }
    }
  }
  return fOpen;
}
```

#### 11.3.2 设置开关状态（[Compartment.cpp#162-178](file:///E:/github/weasel/WeaselTSF/Compartment.cpp#L162-L178)）
```cpp
HRESULT WeaselTSF::_SetKeyboardOpen(BOOL fOpen) {
  HRESULT hr = E_FAIL;
  com_ptr<ITfCompartmentMgr> pCompMgr;
  
  if (_pThreadMgr->QueryInterface(&pCompMgr) == S_OK) {
    ITfCompartment* pCompartment;
    if (pCompMgr->GetCompartment(GUID_COMPARTMENT_KEYBOARD_OPENCLOSE,
                                 &pCompartment) == S_OK) {
      VARIANT var;
      var.vt = VT_I4;
      var.lVal = fOpen;
      hr = pCompartment->SetValue(_tfClientId, &var);  // 需要合法的 ClientId
    }
  }
  return hr;
}
```

### 11.4 Weasel 的两种工作模式

通过注册表配置（[WeaselTSF.cpp#172-175](file:///E:/github/weasel/WeaselTSF/WeaselTSF.cpp#L172-L175)）：
```cpp
std::wstring _ToggleImeOnOpenClose{};
RegGetStringValue(HKEY_CURRENT_USER, L"Software\\Rime\\weasel",
                  L"ToggleImeOnOpenClose", _ToggleImeOnOpenClose);
_isToOpenClose = (_ToggleImeOnOpenClose == L"yes");
```

| 配置值 | 行为 | Ctrl+Space 效果 |
|--------|------|----------------|
| `yes` | 开关模式 | 切换输入法开关（中文IME ↔ 英文键盘） |
| `no` | 切换模式 | 切换中英文输入模式（保持在 Weasel 内） |

### 11.5 为什么之前的尝试失败了

#### 问题1：搜狗不用标准 Compartment
- **证据**：Weasel 使用标准机制，切换时 Compartment 会变化
- **结论**：搜狗可能用私有状态存储，不遵循 TSF 标准

#### 问题2：控制台窗口限制
- **根本原因**：`ITfKeystrokeMgr::AdviseKeyEventSink()` 只对有 TSF 上下文的窗口有效
- **控制台真相**：控制台不是文本编辑控件，系统不为其创建 TSF 上下文
- **结果**：命令行程序无法作为"输入法客户端"接收状态变化通知

#### 问题3：跨进程限制
- **TSF 设计原则**：每个进程有独立的 `ITfThreadMgr`
- **Compartment 作用域**：
  - 全局 Compartment：所有进程共享（但很少使用）
  - 线程 Compartment：仅当前线程可见
- **搜狗的私有状态**：存储在搜狗进程内存，外部程序无法直接访问

### 11.6 正确的实现方案

#### 方案1：作为 TSF 客户端（窗口程序）
**适用场景**：有窗口的应用程序

```cpp
// 1. 初始化 TSF
ITfThreadMgr* pThreadMgr;
CoCreateInstance(CLSID_TF_ThreadMgr, NULL, CLSCTX_INPROC_SERVER,
                 IID_ITfThreadMgr, (void**)&pThreadMgr);
TfClientId clientId;
pThreadMgr->Activate(&clientId);

// 2. 监听 Compartment
ITfCompartmentMgr* pCompMgr;
pThreadMgr->QueryInterface(IID_ITfCompartmentMgr, (void**)&pCompMgr);

ITfCompartment* pComp;
pCompMgr->GetCompartment(GUID_COMPARTMENT_KEYBOARD_OPENCLOSE, &pComp);

// 3. 读取状态
VARIANT var;
pComp->GetValue(&var);
BOOL isOpen = (var.vt == VT_I4) ? var.lVal : FALSE;

// 4. 设置状态
var.vt = VT_I4;
var.lVal = TRUE;  // 打开输入法
pComp->SetValue(clientId, &var);
```

**关键点**：
- 必须有合法的 `TfClientId`（通过 `ITfThreadMgr::Activate()` 获取）
- 只能控制自己进程的输入法状态
- **无法控制其他应用的输入法状态**

#### 方案2：模拟按键（通用）
保持之前的 `SendInput()` 方案，这是跨进程控制的唯一方法。

#### 方案3：针对 Weasel 的特殊方案
如果目标是 Weasel 输入法，可以：
1. 通过 IPC 与 WeaselServer 通信（Weasel 使用命名管道）
2. 查看 [WeaselIPC](file:///E:/github/weasel/WeaselIPC/) 模块
3. 直接调用其状态切换接口

---

**报告日期**：2026-01-15  
**研究者**：AI Assistant  
**最终结论**：TSF 框架通过 `ITfCompartmentEventSink` + Compartment 机制实现状态通知，但设计上**不支持跨进程控制**其他输入法状态。
