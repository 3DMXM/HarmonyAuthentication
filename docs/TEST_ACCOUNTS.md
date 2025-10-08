# 测试账户示例

## 用于测试的示例账户

以下是一些可以用于测试应用功能的示例账户。这些账户使用公开的测试密钥，可以安全地用于开发和演示。

### 示例 1: 基础测试
```
发行者: TestService
账户名: test@example.com
密钥: JBSWY3DPEHPK3PXP
说明: 这是 "Hello!" 的 Base32 编码，标准测试用例
```

### 示例 2: GitHub 风格
```
发行者: GitHub
账户名: developer@github.com
密钥: HXDMVJECJJWSRB3HWIZR4IFUGFTMXBOZ
说明: 模拟 GitHub 账户的测试数据
```

### 示例 3: Google 风格
```
发行者: Google
账户名: user@gmail.com
密钥: MFRGGZDFMZTWQ2LK
说明: 模拟 Google 账户的测试数据
```

### 示例 4: Microsoft 风格
```
发行者: Microsoft
账户名: user@outlook.com
密钥: GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ
说明: 模拟 Microsoft 账户的测试数据
```

### 示例 5: 短密钥测试
```
发行者: ShortKey
账户名: short@test.com
密钥: ORSXG5A=
说明: 测试较短的密钥（需要填充）
```

## 如何使用

1. 打开应用
2. 点击 "添加账户" 按钮
3. 复制上述任一示例的信息
4. 粘贴到相应的输入框
5. 点击 "添加" 按钮

## 验证结果

添加成功后，应用会立即生成 6 位验证码，例如：
- 123 456
- 789 012
- 345 678

验证码每 30 秒自动刷新一次。

## RFC 6238 标准测试向量

如果需要验证算法的正确性，可以使用 RFC 6238 中的标准测试向量：

### 测试密钥
```
密钥 (ASCII): 12345678901234567890
密钥 (Hex): 3132333435363738393031323334353637383930
密钥 (Base32): GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ
```

### 期望输出 (SHA1, 8位数字)
```
时间 (Unix)      | 期望验证码
59              | 94287082
1111111109      | 07081804
1111111111      | 14050471
1234567890      | 89005924
2000000000      | 69279037
20000000000     | 65353130
```

注意: 我们的应用默认生成 6 位验证码，上述测试向量是 8 位的，需要调整配置或取前 6 位进行对比。

## otpauth URI 格式

标准的 otpauth URI 格式如下：

```
otpauth://totp/Example:user@example.com?secret=JBSWY3DPEHPK3PXP&issuer=Example
```

参数说明：
- `totp`: 类型（TOTP 或 HOTP）
- `Example:user@example.com`: 标签（发行者:账户名）
- `secret`: Base32 编码的密钥（必需）
- `issuer`: 发行者名称（可选）
- `digits`: 验证码位数（可选，默认6）
- `period`: 时间周期（可选，默认30秒）
- `algorithm`: 算法（可选，默认SHA1）

## 安全提醒

⚠️ **重要提示**：
1. 这些是**测试密钥**，不要用于真实的账户
2. 不要在生产环境中使用这些示例
3. 真实的密钥应该：
   - 由服务提供方生成
   - 保密且不公开
   - 仅存储在安全的地方
4. 测试完成后建议删除示例账户

## 生成自己的测试密钥

如果需要生成自己的测试密钥，可以：

1. 使用在线工具：https://randomkeygen.com/
2. 使用命令行：
   ```bash
   # Linux/Mac
   head -10 /dev/urandom | base32 | head -1
   ```
3. 使用 Python：
   ```python
   import base64
   import os
   secret = base64.b32encode(os.urandom(20)).decode('utf-8')
   print(secret)
   ```

## 常见问题

### Q: 为什么验证码和其他验证器不同？
A: 确保：
- 密钥完全相同
- 设备时间准确
- 使用相同的参数（位数、周期）

### Q: 如何验证算法正确性？
A: 使用 RFC 6238 标准测试向量，或与其他知名验证器（如 Google Authenticator）对比。

### Q: 可以用真实账户测试吗？
A: 可以，但建议：
- 先在测试账户上验证功能
- 确保有备份恢复码
- 不要删除原有的验证器

---

📝 **提示**: 测试时建议使用虚拟设备或开发机，不要在主力设备上进行测试。
