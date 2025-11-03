import 'dart:math';
import 'package:flutter/material.dart'; 
void main(List<String> args) {
  runApp(DemoPanGestureByFinger());
}
class DemoPanGestureByFinger extends StatefulWidget {
  const DemoPanGestureByFinger({super.key});

  @override
  State<DemoPanGestureByFinger> createState() => _DemoGestureDetectorState();
}

class _DemoPanListenerState extends State<DemoPanGestureByFinger> {
  String networkPath =
      "https://fastly.picsum.photos/id/15/2500/1667.jpg?hmac=Lv03D1Y3AsZ9L2tMMC1KQZekBVaQSDc1waqJ54IHvo4";

  bool isLoading = true;

  List<MyPointerData> _listPointerData = [];
  late Rect rectImage1, rectImage2;
  Rect _startRectImage = Rect.zero;

  Offset _startOffset = Offset.zero;
  double _startAngle = 0.0;
  double mainAngle = 0.0;

  // Thêm biến để theo dõi trạng thái gesture
  bool _isTwoFingerGesture = false;

  Size get screenSize => MediaQuery.sizeOf(context);
  List<MyPointerData> get getPointers => _listPointerData;

  set setPointers(List<MyPointerData> listOffset) {
    _listPointerData = listOffset;
  }

  void addPointer(int id, Offset pos) {
    final List<MyPointerData> currentTouches = List.from(getPointers);
    final List<MyPointerData> newTouches = [
      ...currentTouches,
      MyPointerData(id: id, start: pos, current: pos)
    ];

    if (newTouches.length <= 2) {
      setPointers = newTouches;
    }
  }

  void updatePointer(int pointerId, Offset currentPosition) {
    final index =
        _listPointerData.indexWhere((element) => element.id == pointerId);
    if (index != -1) {
      _listPointerData[index].current = currentPosition;
    } else {
      debugPrint("pointerId = $pointerId not contain target pointer");
    }
  }

  void deletePointer(int pointerId) {
    _listPointerData.removeWhere((element) => element.id == pointerId);
  }

  void _handleOneFingerMove(PointerMoveEvent event) {
    // Chống nhảy khi vừa chuyển từ 2 ngón tay
    if (_isTwoFingerGesture) {
      return;
    }

    final currentPointer = _listPointerData.firstWhere(
      (element) => element.id == event.pointer,
    );

    if (currentPointer.id != -1) {
      Offset delta = event.position - _startOffset;
      rectImage1 = _startRectImage.shift(delta);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      setState(() {
        rectImage1 = Rect.fromCenter(
          center: Offset(screenSize.width / 2, screenSize.height / 2),
          width: screenSize.width * 2 / 3,
          height: screenSize.width * 2 / 3,
        );
        isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: isLoading
          ? CircularProgressIndicator(color: Colors.blue)
          : SafeArea(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Vùng màu xanh với transform
                  Positioned.fromRect(
                    rect: rectImage1,
                    child: Transform.rotate(
                      angle: mainAngle,
                      alignment: Alignment.center,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.blue.withAlpha(70),
                          border: Border.all(
                            color: Colors.blue,
                            width: 2,
                          ),
                        ),
                        width: rectImage1.width,
                        height: rectImage1.height,
                        child: Image.network(
                          networkPath,
                          fit: BoxFit.fill,
                        ),
                      ),
                    ),
                  ),

                  // Hiển thị các điểm chạm (debug)
                  ..._listPointerData.map(
                    (touch) => Positioned(
                      left: touch.current.dx - 20,
                      top: touch.current.dy - 20,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: _listPointerData.length == 2
                              ? Colors.green.withAlpha(150)
                              : Colors.red.withAlpha(150),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Center(
                          child: Text(
                            touch.id.toString(),
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                  ),

                  Positioned.fill(
                    child: Listener(
                      onPointerDown: _onPointerDown,
                      onPointerUp: _onPointerUp,
                      onPointerMove: _onPointerMove,
                      onPointerCancel: _onPointerCancel,
                      child: Container(
                        color: Colors.red,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    ),
                  )
                ],
              ),
            ),
    );
  }

  void _onPointerDown(PointerDownEvent event) {
    // Lưu trạng thái ban đầu khi bắt đầu gesture mới
    if (_listPointerData.isEmpty) {
      _startOffset = event.position;
      _startAngle = mainAngle;
      _startRectImage = rectImage1;
      _isTwoFingerGesture = false;
    }

    addPointer(event.pointer, event.position);
    setState(() {});
  }

  void _onPointerUp(PointerUpEvent event) {
    // Khi chuyển từ 2 ngón tay xuống 1 ngón tay
    if (_listPointerData.length == 2 && _isTwoFingerGesture) {
      _startOffset = event.position; // Cập nhật start offset để tránh nhảy
      _startRectImage = rectImage1; // Cập nhật rect hiện tại
    }

    deletePointer(event.pointer);
    // Reset khi không còn ngón tay nào
    if (_listPointerData.isEmpty) {
      _isTwoFingerGesture = false;
    }

    setState(() {});
  }

  void _onPointerCancel(PointerCancelEvent event) {
    deletePointer(event.pointer);
    if (_listPointerData.isEmpty) {
      _isTwoFingerGesture = false;
    }
    setState(() {});
  }

  void _handleMoveScaleRotate(PointerMoveEvent event) {
    // Cập nhật vị trí pointer
    updatePointer(event.pointer, event.position);

    if (_listPointerData.length == 1) {
      // DI CHUYỂN 1 NGÓN TAY
      _handleOneFingerMove(event);
    } else if (_listPointerData.length == 2) {
      // KẾT HỢP SCALE + XOAY 2 NGÓN TAY
      _handleTwoFingerScaleAndRotation();
    }

    setState(() {});
  }

  void _handleTwoFingerScaleAndRotation() {
    _isTwoFingerGesture = true;

    if (_listPointerData.length == 2) {
      // Lấy thông tin 2 ngón tay
      final MyPointerData finger1 = _listPointerData[0];
      final MyPointerData finger2 = _listPointerData[1];

      // Tính midpoint của 2 ngón tay BAN ĐẦU (tâm scale và xoay)
      Offset startMidpoint = (finger1.start + finger2.start) / 2;

      // Tính midpoint của 2 ngón tay HIỆN TẠI
      Offset currentMidpoint = (finger1.current + finger2.current) / 2;

      // 1. TÍNH SCALE
      final double currentDistance =
          (finger1.current - finger2.current).distance;
      final double previousDistance = (finger1.start - finger2.start).distance;

      double scale = 1.0;
      if (previousDistance != 0.0) {
        scale = currentDistance / previousDistance;
      }

      // 2. TÍNH GÓC XOAY
      final Offset vectorStart = finger2.start - finger1.start;
      final Offset vectorCurrent = finger2.current - finger1.current;

      final double angleStart = atan2(vectorStart.dy, vectorStart.dx);
      final double angleCurrent = atan2(vectorCurrent.dy, vectorCurrent.dx);
      double angleDelta = angleCurrent - angleStart;

      // 3. TÍNH DI CHUYỂN (của midpoint)
      Offset panDelta = currentMidpoint - startMidpoint;

      // 4. ÁP DỤNG TẤT CẢ BIẾN ĐỔI
      _applyCombinedTransformation(startMidpoint, scale, angleDelta, panDelta);
    }
  }

  void _applyCombinedTransformation(
    Offset pivotPoint,
    double scale,
    double angleDelta,
    Offset panDelta,
  ) {
    // Kích thước mới sau scale
    Size newSize = _startRectImage.size * scale;
    // Scale thực tế sau khi clamp
    double actualScale = newSize.width / _startRectImage.width;

    // Vector từ pivot point đến center ban đầu
    Offset pivotToCenterVector = _startRectImage.center - pivotPoint;

    // 1. SCALE: Scale vector từ pivot point
    Offset scaledVector = pivotToCenterVector * actualScale;

    // 2. ROTATION: Xoay vector đã scale quanh pivot point
    Offset rotatedVector = Offset(
      scaledVector.dx * cos(angleDelta) - scaledVector.dy * sin(angleDelta),
      scaledVector.dx * sin(angleDelta) + scaledVector.dy * cos(angleDelta),
    );

    // 3. PAN: Thêm di chuyển của midpoint
    Offset newCenter = pivotPoint + rotatedVector + panDelta;

    // 4. ÁP DỤNG TẤT CẢ
    rectImage1 = Rect.fromCenter(
      center: newCenter,
      width: newSize.width,
      height: newSize.height,
    );

    // Cập nhật góc xoay tổng
    mainAngle = _startAngle + angleDelta;
  }

// Cập nhật hàm PointerMoveEvent để sử dụng hàm mới
  void _onPointerMove(PointerMoveEvent event) {
    _handleMoveScaleRotate(event);
  }

  void _resetToInitial() {
    setState(() {
      rectImage1 = Rect.fromCenter(
        center: Offset(screenSize.width / 2, screenSize.height / 2),
        width: screenSize.width * 2 / 3,
        height: screenSize.width * 2 / 3,
      );
      mainAngle = 0.0;
      _listPointerData.clear();
      _isTwoFingerGesture = false;
    });
  }
}

class _DemoGestureDetectorState extends State<DemoPanGestureByFinger> {
  String networkPath =
      "https://fastly.picsum.photos/id/15/2500/1667.jpg?hmac=Lv03D1Y3AsZ9L2tMMC1KQZekBVaQSDc1waqJ54IHvo4";

  bool isLoading = true;
  late Rect rectImage1;

  double _rotation = 0.0;
  double _startRotation = 0.0;
  Rect _startRect = Rect.zero;
  Offset _startOffset = Offset.zero;

  Size get screenSize => MediaQuery.sizeOf(context);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      setState(() {
        rectImage1 = Rect.fromCenter(
          center: Offset(screenSize.width / 2, screenSize.height / 2),
          width: screenSize.width * 2 / 3,
          height: screenSize.width * 2 / 3,
        );
        isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: Colors.black,
        floatingActionButton: FloatingActionButton(
          onPressed: _resetToInitial,
          child: Icon(Icons.refresh),
        ),
        body: isLoading
            ? CircularProgressIndicator(color: Colors.blue)
            : SafeArea(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Vùng transform với GestureDetector
                    Positioned.fromRect(
                      rect: rectImage1,
                      child: Transform.rotate(
                        angle: _rotation,
                        alignment: Alignment.center,
                        child: GestureDetector(
                          onScaleStart: _onScaleStart,
                          onScaleUpdate: _onScaleUpdate,
                          onScaleEnd: _onScaleEnd,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.blue.withAlpha(70),
                              border: Border.all(
                                color: Colors.blue,
                                width: 2,
                              ),
                            ),
                            width: rectImage1.width,
                            height: rectImage1.height,
                            child: Image.network(
                              networkPath,
                              fit: BoxFit.fill,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  void _onScaleStart(ScaleStartDetails details) {
    _startOffset = details.focalPoint;
    _startRect = rectImage1;
    _startRotation = _rotation;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    Offset delta = details.focalPoint - _startOffset;

    if (details.pointerCount == 1) {
      rectImage1 = _startRect.shift(delta);
    } else if (details.pointerCount == 2) {
      Rect targetRectImage;

      Size targetSize = _startRect.size * details.scale;

      // Vector từ start offset đến center ban đầu
      Offset vectorStartCenterAndStartOffset = _startRect.center - _startOffset;

      // Scale vector từ start offset
      Offset scaleVector = vectorStartCenterAndStartOffset * details.scale;

      // Tính center mới sau scale (giữ nguyên start offset làm tâm scale)
      Offset targetCenter = scaleVector + _startOffset;

      // Tạo rect mới sau scale
      targetRectImage = Rect.fromCenter(
        center: targetCenter,
        width: targetSize.width,
        height: targetSize.height,
      );

      // XOAY: Lấy start offset làm điểm gốc để xoay
      if (details.rotation != 0) {
        // Vector từ start offset đến center mới (sau scale)
        Offset rotationVector = targetCenter - _startOffset;

        // Xoay vector này quanh start offset
        Offset rotatedVector = Offset(
          rotationVector.dx * cos(details.rotation) -
              rotationVector.dy * sin(details.rotation),
          rotationVector.dx * sin(details.rotation) +
              rotationVector.dy * cos(details.rotation),
        );

        // Tính center mới sau khi xoay
        Offset rotatedCenter = _startOffset + rotatedVector;

        // Cập nhật rect với center đã xoay
        targetRectImage = Rect.fromCenter(
          center: rotatedCenter,
          width: targetSize.width,
          height: targetSize.height,
        );
      }

      rectImage1 = targetRectImage.shift(delta);
      _rotation = _startRotation + details.rotation;
    } else {
      throw Exception("Không hỗ trợ.");
    }
    setState(() {});
  }

  void _onScaleEnd(ScaleEndDetails details) {
    debugPrint("ScaleEnd: velocity: ${details.velocity}");
  }

  void _handlePan(ScaleUpdateDetails details) {
    // Di chuyển đơn giản
    Offset delta = details.focalPoint - _startOffset;
    rectImage1 = _startRect.shift(delta);
  }

  void _resetToInitial() {
    setState(() {
      _rotation = 0.0;
      _startRotation = 0.0;
      _startRect = Rect.zero;
    });
  }
}

class MyPointerData {
  final int id;
  final Offset start;
  Offset current;

  MyPointerData({
    required this.id,
    required this.start,
    required this.current,
  });

  @override
  String toString() {
    return "MyPointerData: "
        "id = $id, "
        "start = $start, "
        "current = $current ";
  }
}

