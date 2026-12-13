# CG Lab 3
## 一、基本資料

- **班級：** 資工四 B
- **學號：** 112502021
- **姓名：** 洪瑄伶

## 二、完成項目

### Fundamental

- ✅ (40%) Correctly implement the 3 matrices.
- ✅ (20%) Correctly implement depth buffer.
- ✅ (20%) Correctly implement camera control.
- ✅ (20%) Correctly implement backculling.

## 三、程式執行成果
### 1. Control the 3D models in the inspector
<img width="1240" height="781" alt="image" src="https://github.com/user-attachments/assets/0be0642d-8881-41af-a141-329916d51da7" />

### 2.  Control the 3D models freely in the inspector

<img width="1237" height="770" alt="image" src="https://github.com/user-attachments/assets/d27f5015-a497-4964-966e-ab83615949f6" />

### 3. Once you have completed the getDepth function, the model will be painted with depth buffer.

<img width="1237" height="772" alt="image" src="https://github.com/user-attachments/assets/2ff325f0-0b4b-4353-aa35-e6c2f3f71db7" />


### 4. Backculling

Before backculling:

<img width="1240" height="772" alt="image" src="https://github.com/user-attachments/assets/3f114b1e-a789-4a28-850c-e5b56ec047b4" />

After backculling:

<img width="1242" height="777" alt="image" src="https://github.com/user-attachments/assets/bc76f3bb-82a5-4593-a60a-09a13cb54c4f" />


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

### 3. Model Transformation (Model Matrix)

根據 worldToLocal() 的反矩陣關係，反轉矩陣順序並取反變換即可完成

```
  Matrix4 localToWorld() {
    // TODO HW3
    // You need to calculate the model Matrix here.
    return Matrix4.Trans(transform.position)
            .mult(Matrix4.RotY(transform.rotation.y))
            .mult(Matrix4.RotX(transform.rotation.x))
            .mult(Matrix4.RotZ(transform.rotation.z))
            .mult(Matrix4.Scale(transform.scale));
    }
```

### 4. Camera Transformation (View Matrix)

首先，利用 pos - lookat 算出攝影機的 Z 軸方向，並將向量正規化，讓它的長度變成 1

接著，使用世界座標的上方向向量 topVector = (0, 1, 0)，透過外積（Cross Product）計算出攝影機的 X 軸方向，也就是右方

再利用 Z 軸和 X 軸做外積，得到攝影機真正的 Y 軸方向，也就是上方

最後，將計算出來的三個方向向量放進 View Matrix，並利用內積（Dot Product）計算平移的部分

```
    void setPositionOrientation(Vector3 pos, Vector3 lookat) {
      worldView.makeIdentity();

      // 1. 計算攝影機的 +Z 軸（右手座標系中攝影機朝 -Z 方向觀察，故由 lookat 指向 pos）
      Vector3 zAxis = new Vector3(pos.x - lookat.x, pos.y - lookat.y, pos.z - lookat.z);
      float zLen = sqrt(zAxis.x * zAxis.x + zAxis.y * zAxis.y + zAxis.z * zAxis.z);
      zAxis = new Vector3(zAxis.x / zLen, zAxis.y / zLen, zAxis.z / zLen);

      // 2. 計算攝影機的 +X 軸（右方向）：topVector × zAxis
      Vector3 topVector = new Vector3(0.0f, 1.0f, 0.0f);
      Vector3 xAxis = new Vector3(
        topVector.y * zAxis.z - topVector.z * zAxis.y,
        topVector.z * zAxis.x - topVector.x * zAxis.z,
        topVector.x * zAxis.y - topVector.y * zAxis.x
      );
      float xLen = sqrt(xAxis.x * xAxis.x + xAxis.y * xAxis.y + xAxis.z * xAxis.z);
      xAxis = new Vector3(xAxis.x / xLen, xAxis.y / xLen, xAxis.z / xLen);

      // 3. 計算攝影機的真實 +Y 軸（上方向）：zAxis × xAxis
      Vector3 yAxis = new Vector3(
        zAxis.y * xAxis.z - zAxis.z * xAxis.y,
        zAxis.z * xAxis.x - zAxis.x * xAxis.z,
        zAxis.x * xAxis.y - zAxis.y * xAxis.x
      );

      // 4. 填入 View Matrix (R^T * T(-pos))
      worldView.m[0] = xAxis.x;
      worldView.m[1] = xAxis.y;
      worldView.m[2] = xAxis.z;
      worldView.m[3] = -(xAxis.x * pos.x + xAxis.y * pos.y + xAxis.z * pos.z);

      worldView.m[4] = yAxis.x;
      worldView.m[5] = yAxis.y;
      worldView.m[6] = yAxis.z;
      worldView.m[7] = -(yAxis.x * pos.x + yAxis.y * pos.y + yAxis.z * pos.z);

      worldView.m[8]  = zAxis.x;
      worldView.m[9]  = zAxis.y;
      worldView.m[10] = zAxis.z;
      worldView.m[11] = -(zAxis.x * pos.x + zAxis.y * pos.y + zAxis.z * pos.z);
  }
```

### 5. Perspective Rendering (Projection Matrix)

利用螢幕寬度除以高度，算出畫面的寬高比（aspect ratio）

之後，使用 GH_FOV 計算視角的一半，並透過 radians() 將角度轉換成弧度，再計算其正切值

最後，依照透視投影矩陣的公式，將計算結果填入對應的位置

```
    void setSize(int w, int h, float n, float f) {
      wid = w;
      hei = h;
      near = n;
      far = f;

      // 透視投影矩陣必須將 m[15] 設為 0，因此先歸零
      projection.makeZero();

      float aspect = (float) w / (float) h;
      // GH_FOV 通常以角度 (Degrees) 宣告，需轉為弧度 (Radians)
      float tanHalfFov = tan(radians(GH_FOV * 0.5f));

      projection.m[0]  = 1.0f / (aspect * tanHalfFov);
      projection.m[5]  = 1.0f / tanHalfFov;
      projection.m[10] = -(far + near) / (far - near);
      projection.m[11] = -(2.0f * far * near) / (far - near);
      projection.m[14] = -1.0f;
  }
```
### 6. Depth Buffer

取得三角形的三個頂點，並利用頂點之間的差值計算出兩條邊向量 e1 和 e2

接著，透過外積（Cross Product）計算三角形所在平面的法向量，得到 A、B、C 三個分量

有了法向量之後，就可以利用平面方程式：

A(x - x0) + B(y - y0) + C(z - z0) = 0

將已知的 X、Y 座標代入，進一步求出對應的 Z 值，計算出目前掃描到的像素在三角形表面上的深度

```
public float getDepth(float x, float y, Vector3[] vertex) {
    // 取得三角形三個頂點
    Vector3 v0 = vertex[0];
    Vector3 v1 = vertex[1];
    Vector3 v2 = vertex[2];

    // 計算兩條邊向量 e1 = v1 - v0, e2 = v2 - v0
    float dx1 = v1.x - v0.x;
    float dy1 = v1.y - v0.y;
    float dz1 = v1.z - v0.z;

    float dx2 = v2.x - v0.x;
    float dy2 = v2.y - v0.y;
    float dz2 = v2.z - v0.z;

    // 外積求出三角形所在平面的法向量 N = (A, B, C) = e1 × e2
    float A = dy1 * dz2 - dz1 * dy2;
    float B = dz1 * dx2 - dx1 * dz2;
    float C = dx1 * dy2 - dy1 * dx2;

    // 避免三角形側對攝影機（投影面積為 0）時除以零
    if (Math.abs(C) < 1e-6f) {
        return v0.z;
    }

    // 由平面方程式 A(x - x0) + B(y - y0) + C(z - z0) = 0 解出 z
    return v0.z - (A * (x - v0.x) + B * (y - v0.y)) / C;
}
```

### 7. Camera Control
- 鍵盤控制
  
首先，利用 lookat - cam_position 計算攝影機目前面向的方向，並將它正規化，作為前進和後退的方向（Forward）。接著，再透過外積的概念計算出攝影機右方的方向（Right），讓左右移動可以配合目前的攝影機角度。

接著，根據按下的按鍵來更新攝影機位置和觀察目標點：
- W / S：沿著目前的視線方向前進或後退。
- A / D：沿著攝影機的左右方向平移。
- Q / E：向下或向上移動。
- R：將攝影機恢復到初始位置。
移動時，我會同時更新 cam_position 和 lookat，這樣攝影機移動後，原本的觀察方向也會一起保留，不會突然轉向其他地方。

- 滑鼠控制

滑鼠部分則分成左鍵和右鍵兩種操作

左鍵拖曳時，會根據滑鼠移動的距離計算攝影機需要旋轉的角度。我使用球面座標的方式，將攝影機相對於 lookat 的位置轉換成水平角度（theta）和垂直角度（phi），更新角度後，再轉回原本的 XYZ 座標。這樣就能讓攝影機繞著觀察目標旋轉，也就是 Orbit 的效果。

右鍵拖曳時，則是根據滑鼠上下移動的距離，調整攝影機與 lookat 之間的距離，達到拉近和拉遠的效果（Zoom）。同時也設定最小距離，避免攝影機太靠近觀察目標。

```
void cameraControl() {
    float moveSpeed = 0.2f;
    float rotSpeed = 0.01f;
    float zoomSpeed = 0.05f;

    // 1. 計算目前攝影機的觀察方向（forward）與水平右方向（right）
    float fx = lookat.x - cam_position.x;
    float fy = lookat.y - cam_position.y;
    float fz = lookat.z - cam_position.z;
    float fLen = sqrt(fx * fx + fy * fy + fz * fz);
    if (fLen > 1e-6f) {
        fx /= fLen;
        fy /= fLen;
        fz /= fLen;
    }

    // 配合 Camera.setPositionOrientation 的右手座標系：right = top(0,1,0) × (-forward)
    float rx = -fz;
    float rz = fx;
    float rLen = sqrt(rx * rx + rz * rz);
    if (rLen > 1e-6f) {
        rx /= rLen;
        rz /= rLen;
    }

    // 2. 鍵盤控制：前後左右上下平移攝影機與目標點，按 R 重置視角
    if (keyPressed) {
        if (key == 'w' || key == 'W') {
            cam_position.x += fx * moveSpeed;
            cam_position.y += fy * moveSpeed;
            cam_position.z += fz * moveSpeed;
            lookat.x += fx * moveSpeed;
            lookat.y += fy * moveSpeed;
            lookat.z += fz * moveSpeed;
        }
        if (key == 's' || key == 'S') {
            cam_position.x -= fx * moveSpeed;
            cam_position.y -= fy * moveSpeed;
            cam_position.z -= fz * moveSpeed;
            lookat.x -= fx * moveSpeed;
            lookat.y -= fy * moveSpeed;
            lookat.z -= fz * moveSpeed;
        }
        if (key == 'a' || key == 'A') {
            cam_position.x -= rx * moveSpeed;
            cam_position.z -= rz * moveSpeed;
            lookat.x -= rx * moveSpeed;
            lookat.z -= rz * moveSpeed;
        }
        if (key == 'd' || key == 'D') {
            cam_position.x += rx * moveSpeed;
            cam_position.z += rz * moveSpeed;
            lookat.x += rx * moveSpeed;
            lookat.z += rz * moveSpeed;
        }
        if (key == 'q' || key == 'Q') {
            cam_position.y -= moveSpeed;
            lookat.y -= moveSpeed;
        }
        if (key == 'e' || key == 'E') {
            cam_position.y += moveSpeed;
            lookat.y += moveSpeed;
        }
        if (key == 'r' || key == 'R') {
            cam_position = new Vector3(0, 0, -10);
            lookat = new Vector3(0, 0, 0);
        }
    }

    // 3. 滑鼠控制：限定在左側 3D 繪圖區 (renderer_size) 內拖曳才觸發
    boolean inViewport = (mouseX >= renderer_size.x && mouseX <= renderer_size.z &&
                          mouseY >= renderer_size.y && mouseY <= renderer_size.w);

    if (mousePressed && inViewport) {
        float dx = mouseX - pmouseX;
        float dy = mouseY - pmouseY;

        // 計算攝影機相對於 lookat 的偏移向量與距離
        float ox = cam_position.x - lookat.x;
        float oy = cam_position.y - lookat.y;
        float oz = cam_position.z - lookat.z;
        float radius = sqrt(ox * ox + oy * oy + oz * oz);

        if (radius > 1e-4f) {
            if (mouseButton == LEFT) {
                // 左鍵拖曳：轉為球面座標 (theta, phi) 繞著 lookat 環繞旋轉
                float theta = atan2(ox, oz) - dx * rotSpeed;
                float phi = asin(constrain(oy / radius, -0.999f, 0.999f)) + dy * rotSpeed;
                phi = constrain(phi, -HALF_PI + 0.05f, HALF_PI - 0.05f);

                float horizRadius = radius * cos(phi);
                cam_position.x = lookat.x + horizRadius * sin(theta);
                cam_position.y = lookat.y + radius * sin(phi);
                cam_position.z = lookat.z + horizRadius * cos(theta);
            } else if (mouseButton == RIGHT) {
                // 右鍵上下拖曳：沿視線方向推近或拉遠 (Zoom)
                float newRadius = max(1.0f, radius + dy * zoomSpeed);
                float scale = newRadius / radius;
                cam_position.x = lookat.x + ox * scale;
                cam_position.y = lookat.y + oy * scale;
                cam_position.z = lookat.z + oz * scale;
            }
        }
    }

    // 4. 更新攝影機的 View Matrix
    main_camera.setPositionOrientation(cam_position, lookat);
}
```

### 8. Backculling

將三角形的三個頂點透過 MVP 矩陣轉換到 NDC 座標，接著利用三個頂點的位置，計算出兩條邊的方向，再透過 2D 外積算出 crossZ

這個數值可以用來判斷三角形頂點的排列方向：

crossZ > 0：代表頂點是逆時針排列，視為正面，正常

crossZ < 0：代表頂點是順時針排列，視為背面，直接使用 continue 跳過，不再繪製

crossZ = 0：代表三角形投影後的面積為零，也直接跳過

```
void debugDraw() {
    Matrix4 MVP = main_camera.Matrix().mult(localToWorld());
    for (int i = 0; i < mesh.triangles.size(); i++) {
        Triangle triangle = mesh.triangles.get(i);
        Vector3[] img_pos = new Vector3[3];
        for (int j = 0; j < 3; j++) {
            img_pos[j] = MVP.mult(triangle.verts[j].getVector4(1.0)).homogenized();
        }

        // Back-face Culling：在 NDC 空間計算三角形兩條邊的 2D 外積（有號面積）
        float crossZ = (img_pos[1].x - img_pos[0].x) * (img_pos[2].y - img_pos[0].y)
                     - (img_pos[1].y - img_pos[0].y) * (img_pos[2].x - img_pos[0].x);
        if (crossZ <= 0) {
            continue;
        }

        for (int j = 0; j < img_pos.length; j++) {
            img_pos[j] = new Vector3(map(img_pos[j].x, -1, 1, renderer_size.x, renderer_size.z),
                    map(img_pos[j].y, -1, 1, renderer_size.y, renderer_size.w), img_pos[j].z);
        }

        CGLine(img_pos[0].x, img_pos[0].y, img_pos[1].x, img_pos[1].y);
        CGLine(img_pos[1].x, img_pos[1].y, img_pos[2].x, img_pos[2].y);
        CGLine(img_pos[2].x, img_pos[2].y, img_pos[0].x, img_pos[0].y);
    }
}

```

