import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zakkiyah_admin_app/constants/images/images.dart';
import 'package:zakkiyah_admin_app/widgets/responsive_frame.dart';

class TileItemsScreen extends StatefulWidget {
  const TileItemsScreen({
    super.key,
    required this.title,
    this.initialItems,
    this.defaultAddImagePath = AppImages.shapes,
    this.breadcrumbTitles,
  });

  final String title;
  final List<TileItemData>? initialItems;
  final String defaultAddImagePath;
  final List<String>? breadcrumbTitles;

  @override
  State<TileItemsScreen> createState() => _TileItemsScreenState();
}

class _TileItemsScreenState extends State<TileItemsScreen> {
  late List<TileItemData> _items;
  final List<List<TileItemData>> _undoStack = <List<TileItemData>>[];
  final List<List<TileItemData>> _redoStack = <List<TileItemData>>[];
  final PageController _pageController = PageController();
  int _currentPage = 0;
  static const int _tilesPerPage = 8;

  @override
  void initState() {
    super.initState();
    _items = widget.initialItems != null
        ? List<TileItemData>.from(widget.initialItems!)
        : List<TileItemData>.generate(
            8,
            (int index) => TileItemData(
              title: '${widget.title} ${index + 1}',
              imagePath: widget.defaultAddImagePath,
            ),
          );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ResponsiveFrame(
          tabletMaxWidth: 1300,
          child: Column(
            children: <Widget>[
              Container(
                height: 56.h,
                color: Colors.black,
                padding: EdgeInsets.symmetric(horizontal: 8.w),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: (widget.breadcrumbTitles ?? <String>['Home', widget.title])
                              .map(
                                (String title) => Padding(
                                  padding: EdgeInsets.only(right: 12.w),
                                  child: Text(
                                    title,
                                    style: TextStyle(color: Colors.white, fontSize: 20.sp),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ),
                    Icon(Icons.menu, color: Colors.white, size: 24.w),
                  ],
                ),

              ),
              Container(
                height: 80.h,
                color: const Color(0xFF63CCF8),
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                child: Row(
                  children: <Widget>[
                    CircleAvatar(
                      radius: 24.r,
                      backgroundColor: Colors.white,
                      child: ClipOval(
                        child: Image.asset(
                          AppImages.homeAvatar,
                          width: 64.w,
                          height: 64.w,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              Icon(Icons.person, size: 16.w, color: Colors.blueGrey),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text('Good Morning Zakkiyah!', style: TextStyle(fontSize: 22.sp)),
                    const Spacer(),
                    Icon(Icons.volume_up_outlined, size: 30.w, color: Colors.black),
                    SizedBox(width: 8.w),
                    Icon(Icons.help_outline, size: 30.w, color: Colors.black),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(10.w),
                  child: Row(
                    children: <Widget>[
                      _leftActionRail(),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: _pageItems.length,
                          onPageChanged: (int index) {
                            setState(() => _currentPage = index);
                          },
                          itemBuilder: (_, int pageIndex) {
                            final List<TileItemData> items = _pageItems[pageIndex];
                            return GridView.builder(
                              itemCount: items.length,
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 10.w,
                                mainAxisSpacing: 10.h,
                                childAspectRatio: 0.68,
                              ),
                              itemBuilder: (_, int index) {
                                final int actualIndex = (pageIndex * _tilesPerPage) + index;
                                return _itemCard(items[index], actualIndex);
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _itemCard(TileItemData item, int index) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        children: <Widget>[
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
            child: Row(
              children: <Widget>[
                _circleAction(Colors.red, Icons.delete, () => _deleteItem(index)),
                const Spacer(),
                _circleAction(Colors.black, Icons.edit, () => _editItem(index)),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: Image.asset(
                item.imagePath ?? AppImages.shapes,
                width: 120.w,
                height: 120.h,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.image_outlined,
                  color: Colors.black45,
                  size: 34.w,
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 8.h),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F0F0),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(14.r),
                bottomRight: Radius.circular(14.r),
              ),
            ),
            child: Text(
              item.title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleAction(Color color, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: CircleAvatar(
        radius: 12.r,
        backgroundColor: color,
        child: Icon(icon, color: Colors.white, size: 14.w),
      ),
    );
  }

  Widget _leftActionRail() {
    return Container(
      width: 92.w,
      decoration: BoxDecoration(
        color: const Color(0xFFE3E3E3),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        children: <Widget>[
          SizedBox(height: 8.h),
          _railIcon(
            icon: Icons.arrow_back,
            label: 'Back',
            onTap: () => Navigator.pop(context),
          ),
          SizedBox(height: 8.h),
          _railIcon(icon: Icons.add_box_outlined, label: 'Add', onTap: _addNew),
          SizedBox(height: 20.h),
          _railIcon(
            icon: Icons.undo,
            label: 'Undo',
            onTap: _undoStack.isNotEmpty ? _undo : () {},
          ),
          SizedBox(height: 20.h),
          _railIcon(
            icon: Icons.redo,
            label: 'Redo',
            onTap: _redoStack.isNotEmpty ? _redo : () {},
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              GestureDetector(
                onTap: _currentPage > 0
                    ? () => _pageController.previousPage(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeInOut,
                        )
                    : null,
                child: Icon(
                  Icons.chevron_left,
                  size: 20.w,
                  color: _currentPage > 0 ? Colors.black54 : Colors.black26,
                ),
              ),
              SizedBox(width: 6.w),
              Text(
                '${_currentPage + 1}/${_pageItems.length}',
                style: TextStyle(fontSize: 14.sp),
              ),
              SizedBox(width: 6.w),
              GestureDetector(
                onTap: _currentPage < _pageItems.length - 1
                    ? () => _pageController.nextPage(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeInOut,
                        )
                    : null,
                child: Icon(
                  Icons.chevron_right,
                  size: 20.w,
                  color: _currentPage < _pageItems.length - 1
                      ? Colors.black54
                      : Colors.black26,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
        ],
      ),
    );
  }

  Widget _railIcon({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        width: 64.w,
        padding: EdgeInsets.symmetric(vertical: 8.h),
        decoration: BoxDecoration(
          color: const Color(0xFFF2F2F2),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Column(
          children: <Widget>[
            Icon(icon, size: 22.w, color: Colors.black54),
            SizedBox(height: 3.h),
            Text(label, style: TextStyle(fontSize: 10.sp)),
          ],
        ),
      ),
    );
  }

  void _captureStateForUndo() {
    _undoStack.add(List<TileItemData>.from(_items));
    _redoStack.clear();
  }

  List<List<TileItemData>> get _pageItems {
    if (_items.isEmpty) {
      return <List<TileItemData>>[<TileItemData>[]];
    }
    final List<List<TileItemData>> pages = <List<TileItemData>>[];
    for (int i = 0; i < _items.length; i += _tilesPerPage) {
      pages.add(
        _items.sublist(
          i,
          (i + _tilesPerPage > _items.length) ? _items.length : i + _tilesPerPage,
        ),
      );
    }
    return pages;
  }

  void _deleteItem(int index) {
    _captureStateForUndo();
    setState(() => _items.removeAt(index));
  }

  void _addNew() {
    _captureStateForUndo();
    setState(() {
      _items.add(
        TileItemData(
          title: 'New Item',
          imagePath: widget.defaultAddImagePath,
        ),
      );
    });
  }

  Future<void> _editItem(int index) async {
    final TextEditingController controller = TextEditingController(text: _items[index].title);
    final String? updated = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Edit Item'),
        content: TextField(controller: controller),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (updated == null || updated.isEmpty) return;
    _captureStateForUndo();
    setState(() => _items[index] = _items[index].copyWith(title: updated));
  }

  void _undo() {
    if (_undoStack.isEmpty) return;
    _redoStack.add(List<TileItemData>.from(_items));
    setState(() => _items = _undoStack.removeLast());
  }

  void _redo() {
    if (_redoStack.isEmpty) return;
    _undoStack.add(List<TileItemData>.from(_items));
    setState(() => _items = _redoStack.removeLast());
  }
}

class TileItemData {
  const TileItemData({required this.title, required this.imagePath});

  final String title;
  final String? imagePath;

  TileItemData copyWith({String? title, String? imagePath}) {
    return TileItemData(
      title: title ?? this.title,
      imagePath: imagePath ?? this.imagePath,
    );
  }
}
