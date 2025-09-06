## ✅ 脚本功能说明

1. **复制原始 `system.img` 为 `system-patched.img`**
2. **挂载 `system-patched.img` 到挂载点目录**
3. **查找并签名挂载点中的所有 APK 文件（包括子目录）**
4. **重写每个 APK 为 zipalign + 新签名版本**
5. **卸载挂载点**
6. ✅ **原始 system.img 保持不变**，所有修改都在 `system-patched.img` 中完成

---

### 📁 所需文件结构

```
your_project/
├── system.img                  # 原始系统镜像
├── certs/
│   ├── platform.pk8
│   └── platform.x509.pem
├── signapk.jar
├── resign_img_directly.sh     
```

---


## ✅ 使用说明

1. **使用 `openssl` 生成密钥对和证书：**

    ```bash
    mkdir certs 
    cd certs
   
    # 生成私钥（PKCS#8 DER 格式）
    openssl genrsa -out platform.pem 2048
    openssl pkcs8 -topk8 -inform PEM -outform DER -in platform.pem -out platform.pk8 -nocrypt
    
    # 生成自签名证书
    openssl req -new -x509 -key platform.pem -out platform.x509.pem -days 36500 -subj "/CN=Android Platform/O=MyCompany/C=US"
    ```

2. **赋予执行权限并运行：**

   ```bash
   chmod +x resign_img_directly.sh
   sudo ./resign_img_directly.sh
   ```

---

## 🔍 运行后会得到

* ✅ 新镜像：`system-patched.img`
* ✅ 其中所有 APK 都重新签名并 zipalign
* ✅ 原始 `system.img` 完全未被修改

---
