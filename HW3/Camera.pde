public class Camera {
    Matrix4 projection = new Matrix4();
    Matrix4 worldView = new Matrix4();
    int wid;
    int hei;
    float near;
    float far;
    Transform transform;

    Camera() {
        wid = 256;
        hei = 256;
        worldView.makeIdentity();
        projection.makeIdentity();
        transform = new Transform();
    }

    Matrix4 inverseProjection() {
        Matrix4 invProjection = Matrix4.Zero();
        float a = projection.m[0];
        float b = projection.m[5];
        float c = projection.m[10];
        float d = projection.m[11];
        float e = projection.m[14];
        invProjection.m[0] = 1.0f / a;
        invProjection.m[5] = 1.0f / b;
        invProjection.m[11] = 1.0f / e;
        invProjection.m[14] = 1.0f / d;
        invProjection.m[15] = -c / (d * e);
        return invProjection;
    }

    Matrix4 Matrix() {
        return projection.mult(worldView);
    }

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

    void setPositionOrientation(Vector3 pos, float rotX, float rotY) {

    }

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
}
