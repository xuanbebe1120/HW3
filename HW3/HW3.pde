import javax.swing.JFileChooser;
import javax.swing.filechooser.FileNameExtensionFilter;

public Vector4 renderer_size;
static public float GH_FOV = 45.0f;
static public float GH_NEAR_MIN = 1e-3f;
static public float GH_NEAR_MAX = 1e-1f;
static public float GH_FAR = 1000.0f;

public boolean debug = true;

public float[] GH_DEPTH;
public PImage renderBuffer;

Engine engine;
Camera main_camera;
Vector3 cam_position;
Vector3 lookat;

void setup() {
    size(1000, 600);
    renderer_size = new Vector4(20, 50, 520, 550);
    cam_position = new Vector3(0, 0, -10);
    lookat = new Vector3(0, 0, 0);
    setDepthBuffer();
    main_camera = new Camera();
    engine = new Engine();

}

void setDepthBuffer(){
    renderBuffer = new PImage(int(renderer_size.z - renderer_size.x) , int(renderer_size.w - renderer_size.y));
    GH_DEPTH = new float[int(renderer_size.z - renderer_size.x) * int(renderer_size.w - renderer_size.y)];
    for(int i = 0 ; i < GH_DEPTH.length;i++){
        GH_DEPTH[i] = 1.0;
        renderBuffer.pixels[i] = color(1.0*250);
    }
}

void draw() {
    background(255);

    engine.run();
    cameraControl();
}

String selectFile() {
    JFileChooser fileChooser = new JFileChooser();
    fileChooser.setCurrentDirectory(new File("."));
    fileChooser.setFileSelectionMode(JFileChooser.FILES_ONLY);
    FileNameExtensionFilter filter = new FileNameExtensionFilter("Obj Files", "obj");
    fileChooser.setFileFilter(filter);

    int result = fileChooser.showOpenDialog(null);
    if (result == JFileChooser.APPROVE_OPTION) {
        String filePath = fileChooser.getSelectedFile().getAbsolutePath();
        return filePath;
    }
    return "";
}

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
