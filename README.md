# CG Lab 3
## 一、基本資料

- **班級：** 資工四 B
- **學號：** 112502021
- **姓名：** 洪瑄伶

## 四、程式實作說明
### 1. Rotation Matrix (Y-axis)
由課堂內容可知Y軸的旋轉矩陣為：

<img width="492" height="187" alt="image" src="https://github.com/user-attachments/assets/6f4fdc51-2181-4793-97d2-87d347a8436e" />

```
  void makeRotY(float a) {
  // Y-axis rotation matrix
    makeIdentity();

    m[0] = cos(a);
    m[2] = sin(a);

    m[8] = -sin(a);
    m[10] = cos(a);
  }
```


### 2. Matrix4::makeRotX(float a)
由課堂內容可知X軸的旋轉矩陣為：

<img width="471" height="200" alt="image" src="https://github.com/user-attachments/assets/d325d299-fc08-490b-a4ca-cb33d6537180" />

```
  void makeRotX(float a) {
  // X-axis rotation matrix
    makeIdentity();

    m[5] = cos(a);
    m[6] = -sin(a);

    m[9] = sin(a);
    m[10] = cos(a);
  }
```
