import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class ShowMessages {

  void showSnackBarRed(title, message) async {
    // if(kIsWeb){
      Get.snackbar('', message,
        padding: const EdgeInsets.only(left: 20,right: 20,top: 8,bottom: 14),
        backgroundColor: Color(0xFF525252).withOpacity(1),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        snackPosition: SnackPosition.BOTTOM,
        maxWidth: kIsWeb ? 400 : Get.width,
        titleText: const SizedBox.shrink(),
        margin: const EdgeInsets.all(30),
        borderRadius: 6,
        animationDuration: const Duration(microseconds: 4000),

      );
    // }
    // else {
    //   final context = Get.overlayContext;
    //   if (context == null) return;
    //   final overlay = Overlay.of(context);
    //   late OverlayEntry overlayEntry;
    //   overlayEntry = OverlayEntry(
    //     builder: (context) => CenteredToastWidget(
    //       message: message,
    //       onClose: () {
    //         overlayEntry.remove();
    //       },
    //     ),
    //   );
    //
    //   overlay.insert(overlayEntry);
    //
    //   // overlay.insert(overlayEntry);
    //
    //   Future.delayed(const Duration(milliseconds: 4000)).then((_) {
    //     overlayEntry.remove();
    //   });
    // }
  }


  void showSnackBarGreen(title, message) {
    // if(kIsWeb){
      Get.snackbar('', message,
        padding: const EdgeInsets.only(left: 20,right: 20,top: 8,bottom: 14),
        backgroundColor: Color(0xFF525252).withOpacity(1),
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
        snackPosition: SnackPosition.TOP,
        maxWidth: kIsWeb ? 400 : Get.width,
        titleText: const SizedBox.shrink(),
        margin: const EdgeInsets.all(30),
        borderRadius: 6,
        animationDuration: const Duration(microseconds: 4000),

      );
    // }
    // else {
    //   final context = Get.overlayContext;
    //   if (context == null) return;
    //   final overlay = Overlay.of(context);
    //   late OverlayEntry overlayEntry;
    //   overlayEntry = OverlayEntry(
    //     builder: (context) => CenteredToastWidget(
    //       message: message,
    //       onClose: () {
    //         overlayEntry.remove();
    //       },
    //     ),
    //   );
    //
    //   overlay.insert(overlayEntry);
    //
    //   Future.delayed(const Duration(milliseconds: 4000)).then((_) {
    //     overlayEntry.remove();
    //   });
    // }
  }

}

class CenteredToastWidget extends StatefulWidget {
  final String message;
  final VoidCallback onClose;
  const CenteredToastWidget({super.key, required this.message,required this.onClose});

  @override
  State<CenteredToastWidget> createState() => _CenteredToastWidgetState();
}

class _CenteredToastWidgetState extends State<CenteredToastWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(_controller);

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Material(
        color: Colors.transparent,
        child: Center(
          child: Transform.translate(
            offset: const Offset(0, 220),
            child: FadeTransition(
              opacity: _opacity,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF333333),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Message Section
                    Expanded(
                      child: Text(
                        widget.message,
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: Colors.white,
                            height: 20/14
                        ),
                      ),
                    ),
                    // Cross Icon
                    GestureDetector(
                      onTap: widget.onClose,
                      child: const Padding(
                        padding: EdgeInsets.only(left: 12.0, top: 2),
                        child: Icon(Icons.close, color: Colors.white, size: 20),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

