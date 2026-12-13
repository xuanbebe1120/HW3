public void CGLine(float x1, float y1, float x2, float y2) {
    stroke(0);
    line(x1, y1, x2, y2);
}

public boolean outOfBoundary(float x, float y) {
    if (x < 0 || x >= width || y < 0 || y >= height)
        return true;
    return false;
}

public void drawPoint(float x, float y, color c) {
    int index = (int) y * width + (int) x;
    if (outOfBoundary(x, y))
        return;
    pixels[index] = c;
}

public float distance(Vector3 a, Vector3 b) {
    Vector3 c = a.sub(b);
    return sqrt(Vector3.dot(c, c));
}

boolean pnpoly(float x, float y, Vector3[] vertexes) {

    boolean inside = false;
    int n = vertexes.length;

    if (n < 3) {
        return false;
    }

    // 逐一檢查多邊形的每一條邊
    for (int i = 0, j = n - 1; i < n; j = i++) {

        float xi = vertexes[i].x;
        float yi = vertexes[i].y;

        float xj = vertexes[j].x;
        float yj = vertexes[j].y;

        // 判斷射線是否可能穿過這條邊
        boolean intersect = ((yi > y) != (yj > y));

        if (intersect) {

            // 計算射線與這條邊的交點 X 座標
            float crossX = (xj - xi) * (y - yi)
                         / (yj - yi) + xi;

            // 如果交點位於測試點右側，代表相交一次
            if (x < crossX) {
                inside = !inside;
            }
        }
    }

    return inside;
}

public Vector3[] findBoundBox(Vector3[] v) {

    // 避免輸入空陣列
    if (v.length == 0) {
        return new Vector3[] {
            new Vector3(0, 0, 0),
            new Vector3(0, 0, 0)
        };
    }

    // 初始化最大與最小座標
    float minX = Float.MAX_VALUE;
    float minY = Float.MAX_VALUE;

    float maxX = -Float.MAX_VALUE;
    float maxY = -Float.MAX_VALUE;

    // 遍歷所有頂點，尋找最大與最小座標
    for (int i = 0; i < v.length; i++) {

        minX = Math.min(minX, v[i].x);
        minY = Math.min(minY, v[i].y);

        maxX = Math.max(maxX, v[i].x);
        maxY = Math.max(maxY, v[i].y);
    }

    // 左上角與右下角
    Vector3 recordminV = new Vector3(minX, minY, 0);
    Vector3 recordmaxV = new Vector3(maxX, maxY, 0);

    Vector3[] result = {
        recordminV,
        recordmaxV
    };

    return result;
}

public Vector3[] Sutherland_Hodgman_algorithm(
    Vector3[] points,
    Vector3[] boundary
) {

    ArrayList<Vector3> input = new ArrayList<Vector3>();
    ArrayList<Vector3> output = new ArrayList<Vector3>();

    // 將原始多邊形頂點放入 input
    for (int i = 0; i < points.length; i++) {
        input.add(points[i]);
    }

    if (points.length < 3 || boundary.length < 3) {
        return new Vector3[0];
    }

    // 判斷裁切邊界的方向（順時針或逆時針）
    float area = 0;

    for (int i = 0; i < boundary.length; i++) {
        int next = (i + 1) % boundary.length;

        area += boundary[i].x * boundary[next].y
              - boundary[next].x * boundary[i].y;
    }

    float orientation = area >= 0 ? 1.0f : -1.0f;

    // 逐一使用 boundary 的每條邊進行裁切
    for (int i = 0; i < boundary.length; i++) {

        Vector3 a = boundary[i];
        Vector3 b = boundary[(i + 1) % boundary.length];

        output.clear();

        if (input.size() == 0) {
            break;
        }

        // 從最後一個頂點開始
        Vector3 s = input.get(input.size() - 1);

        for (int j = 0; j < input.size(); j++) {

            Vector3 e = input.get(j);

            // 判斷 S 是否在裁切邊界內
            float crossS =
                (b.x - a.x) * (s.y - a.y)
              - (b.y - a.y) * (s.x - a.x);

            boolean sInside = orientation * crossS >= -0.00001f;

            // 判斷 E 是否在裁切邊界內
            float crossE =
                (b.x - a.x) * (e.y - a.y)
              - (b.y - a.y) * (e.x - a.x);

            boolean eInside = orientation * crossE >= -0.00001f;


            // Case 1：Inside -> Inside
            if (sInside && eInside) {

                output.add(e);
            }

            // Case 2：Inside -> Outside
            else if (sInside && !eInside) {

                // 計算線段與裁切邊界的交點
                float dx = e.x - s.x;
                float dy = e.y - s.y;

                float ex = b.x - a.x;
                float ey = b.y - a.y;

                float denominator = dx * ey - dy * ex;

                if (Math.abs(denominator) > 0.000001f) {

                    float t = (
                        (a.x - s.x) * ey
                      - (a.y - s.y) * ex
                    ) / denominator;

                    Vector3 intersection = new Vector3(
                        s.x + t * dx,
                        s.y + t * dy,
                        s.z + t * (e.z - s.z)
                    );

                    output.add(intersection);
                }
            }

            // Case 3：Outside -> Inside
            else if (!sInside && eInside) {

                // 計算線段與裁切邊界的交點
                float dx = e.x - s.x;
                float dy = e.y - s.y;

                float ex = b.x - a.x;
                float ey = b.y - a.y;

                float denominator = dx * ey - dy * ex;

                if (Math.abs(denominator) > 0.000001f) {

                    float t = (
                        (a.x - s.x) * ey
                      - (a.y - s.y) * ex
                    ) / denominator;

                    Vector3 intersection = new Vector3(
                        s.x + t * dx,
                        s.y + t * dy,
                        s.z + t * (e.z - s.z)
                    );

                    output.add(intersection);
                }

                output.add(e);
            }

            // Case 4：Outside -> Outside
            // 不需要加入任何頂點

            // 移動到下一個頂點
            s = e;
        }

        // 將本次裁切結果作為下一次裁切的輸入
        input.clear();
        input.addAll(output);
    }

    // 將 ArrayList 轉換成 Vector3[]
    Vector3[] result = new Vector3[input.size()];

    for (int i = 0; i < input.size(); i++) {
        result[i] = input.get(i);
    }

    return result;
}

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

float[] barycentric(Vector3 P, Vector4[] verts) {

    Vector3 A = verts[0].homogenized();
    Vector3 B = verts[1].homogenized();
    Vector3 C = verts[2].homogenized();

    // TODO HW4
    // Calculate the barycentric coordinates of point P in the triangle verts using
    // the barycentric coordinate system.

    float[] result = { 0.0, 0.0, 0.0 };

    return result;
}
