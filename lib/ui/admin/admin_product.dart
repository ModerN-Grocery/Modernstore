import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:modern_grocery/bloc/Categories_/GetAllCategories/get_all_categories_bloc.dart';

import 'package:modern_grocery/bloc/Product_/product image delete/delete_image_bloc.dart';
import 'package:modern_grocery/bloc/Product_/product delete/delete_product_bloc.dart';
import 'package:modern_grocery/bloc/Product_/createProduct/create_product_bloc.dart'; // Keep this for the dialog
import 'package:modern_grocery/bloc/Product_/update_product/update_product_bloc.dart';
import 'package:modern_grocery/bloc/Product_/get_all_product/get_all_product_bloc.dart';
import 'package:modern_grocery/repositery/model/product/getAllProduct.dart';
import 'package:badges/badges.dart' as badges;

import '../../widgets/responsive.dart';
import '../../widgets/utils.dart';
import '../../services/product_excel_export_service.dart';

// Constants for reusability
class _AppConstants {
  static const primaryColor = Color(0xFFF5E9B5);
  static const backgroundColor = Color(0XFF0A0909);
  static const textColor = Color(0xFFFCF8E8);
  static const accentColor = Colors.green;
  static const buttonColor = Color(0xFFFFF1C5);
  static const dialogRadius = 12.0;
  static const cardShadowColor =
      Colors.black54; // Corrected from Colors.black54
  static const cardHeight = 270.0;
  static const cardWidth = 190.0;
}

class AdminProduct extends StatefulWidget {
  const AdminProduct({super.key});

  @override
  State<AdminProduct> createState() => _AdminProductState();
}

class _AdminProductState extends State<AdminProduct> {
  File? _image;
  String? _imageFileType;
  bool _isUploading = false;
  List<String>? networkImageUrls; // Changed from single String to List
  String? selectedCategoryId;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // New variables for Selectable Quantities
  final TextEditingController quantityController = TextEditingController();
  List<String> _selectableQuantities = [];

  @override
  void initState() {
    super.initState();
    // Fetch all products and categories when the widget initializes
    BlocProvider.of<GetAllProductBloc>(context).add(fetchGetAllProduct(''));
    BlocProvider.of<GetAllCategoriesBloc>(context).add(fetchGetAllCategories());
  }

  final ImagePicker _picker = ImagePicker();
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController subNameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  String? _selectedUnit;
  final List<String> _unitOptions = [
    "KG",
    "G",
    "MG",
    "LTR",
    "PCS",
    "BOX",
    "PACKET"
  ];
  final TextEditingController sellingPriceController = TextEditingController();
  final TextEditingController discountController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  void _onMrpChanged(String value, StateSetter setStateDialog) {
    final basePrice = double.tryParse(value.trim());
    if (basePrice == null || basePrice <= 0) {
      setStateDialog(() {});
      return;
    }

    final discount = double.tryParse(discountController.text.trim());
    if (discount != null && discount >= 0 && discount <= 100) {
      final selling = basePrice - (basePrice * discount / 100);
      sellingPriceController.text =
          selling % 1 == 0 ? selling.toInt().toString() : selling.toStringAsFixed(2);
    } else {
      final selling = double.tryParse(sellingPriceController.text.trim());
      if (selling != null && selling >= 0 && selling <= basePrice) {
        final disc = ((basePrice - selling) / basePrice) * 100;
        discountController.text = disc.round().toString();
      }
    }
    setStateDialog(() {});
  }

  void _onSellingPriceChanged(String value, StateSetter setStateDialog) {
    final basePrice = double.tryParse(priceController.text.trim());
    final selling = double.tryParse(value.trim());

    if (basePrice != null && basePrice > 0 && selling != null) {
      if (selling <= basePrice && selling >= 0) {
        final discount = ((basePrice - selling) / basePrice) * 100;
        discountController.text = discount.round().toString();
      } else {
        discountController.text = '0';
      }
    } else if (value.trim().isEmpty) {
      discountController.text = '';
    }
    setStateDialog(() {});
  }

  void _onDiscountChanged(String value, StateSetter setStateDialog) {
    final basePrice = double.tryParse(priceController.text.trim());
    final discount = double.tryParse(value.trim());

    if (basePrice != null && basePrice > 0) {
      if (discount != null && discount >= 0 && discount <= 100) {
        final selling = basePrice - (basePrice * discount / 100);
        sellingPriceController.text =
            selling % 1 == 0 ? selling.toInt().toString() : selling.toStringAsFixed(2);
      } else if (value.trim().isEmpty) {
        sellingPriceController.text =
            basePrice % 1 == 0 ? basePrice.toInt().toString() : basePrice.toStringAsFixed(2);
      }
    }
    setStateDialog(() {});
  }

  String _calculateDiscountPercentage() {
    final discText = discountController.text.trim();
    if (discText.isNotEmpty) {
      final parsed = double.tryParse(discText);
      if (parsed != null && parsed >= 0 && parsed <= 100) {
        return parsed.round().toString();
      }
    }

    final basePrice = double.tryParse(priceController.text.trim()) ?? 0.0;
    final sellingPrice =
        double.tryParse(sellingPriceController.text.trim()) ?? basePrice;

    if (basePrice <= 0 || sellingPrice >= basePrice) {
      return '0';
    }

    final discount = ((basePrice - sellingPrice) / basePrice) * 100;
    return discount.round().toString();
  }

  @override
  void dispose() {
    _searchController.dispose();
    nameController.dispose();
    subNameController.dispose();
    priceController.dispose();
    sellingPriceController.dispose();
    discountController.dispose();
    descriptionController.dispose();
    quantityController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        final imageFile = File(pickedFile.path);
        final bytes = await imageFile.readAsBytes();

        final isJpeg = bytes.length > 2 && bytes[0] == 0xFF && bytes[1] == 0xD8;
        final isPng = bytes.length > 4 &&
            bytes[0] == 0x89 &&
            bytes[1] == 0x50 &&
            bytes[2] == 0x4E &&
            bytes[3] == 0x47;

        if (!isJpeg && !isPng) {
          Utils.showToast('Only JPEG or PNG images are allowed');
          return;
        }

        setState(() {
          _image = imageFile;
          _imageFileType = isJpeg ? 'jpeg' : 'png';
        });
      }
    } catch (e) {
      Utils.showToast('Error picking image: $e');
    }
  }

  void _showAddProductDialog(BuildContext context) {
    _selectableQuantities.clear();
    quantityController.clear();
    nameController.clear();
    subNameController.clear();
    priceController.clear();
    sellingPriceController.clear();
    discountController.clear();
    descriptionController.clear();
    _selectedUnit = null;
    selectedCategoryId = null;
    _image = null;
    networkImageUrls = null;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(builder: (context, setStateDialog) {
          return BlocListener<CreateProductBloc, CreateProductState>(
            // Use the CreateProductBloc from the parent context
            listener: (ctx, state) {
              if (state is CreateProductILoading) {
                setStateDialog(() => _isUploading = true);
              } else {
                setStateDialog(() => _isUploading = false);
              }

              if (state is CreateProductLoaded) {
                // ✅ Clear form + image
                setState(() {
                  _image = null;
                  networkImageUrls = null;
                  selectedCategoryId = null;
                  nameController.clear();
                  subNameController.clear();
                  priceController.clear();
                  _selectedUnit = null;
                  sellingPriceController.clear();
                  discountController.clear();
                  descriptionController.clear();
                  _selectableQuantities = [];
                  quantityController.clear();
                });

                // ✅ Refresh product list
                context.read<GetAllProductBloc>().add(fetchGetAllProduct(''));

                // ✅ Close dialog
                Navigator.of(dialogContext).pop();

                // ✅ Show success
                Utils.showToast('Product added successfully');
              } else if (state is CreateProductError) {
                Utils().toastMessage(state.message);

                // ScaffoldMessenger.of(context).showSnackBar(
                //   SnackBar(
                //     content: Text(
                //         'Failed to create product: ${state.message}'),
                //     backgroundColor: Colors.red,
                //     duration: const Duration(seconds: 0),
                //   ),
                // );
                print(state.message);
              }
            },
            child: AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(_AppConstants.dialogRadius),
              ), // Use constant
              backgroundColor:
                  const Color(0xFFFCF8E8), // Light background for dialog
              title: const Text(
                'Add Product',
                style: TextStyle(color: Color(0xFF0A0909)), // Dark text
              ),
              content: _buildAddProductForm(
                  setStateDialog), // just extracted below for cleanliness
              actions: _buildDialogActions(context),
            ),
          );
        });
      },
    );
  }

  void _showEditProductDialog(BuildContext context, Data productData) {
    // Prefill data for editing
    nameController.text = productData.name ?? '';
    subNameController.text = productData.subName ?? '';
    priceController.text = productData.basePrice?.toString() ?? '';
    _selectedUnit = null;
    if (productData.unit != null) {
      if (_unitOptions.contains(productData.unit!.toUpperCase())) {
        _selectedUnit = productData.unit!.toUpperCase();
      }
    }
    final double base = (productData.basePrice ?? 0).toDouble();
    final double disc = (productData.discountPercentage ?? 0).toDouble();
    if (base > 0 && disc > 0) {
      final double selling = base - (base * disc / 100);
      sellingPriceController.text =
          selling % 1 == 0 ? selling.toInt().toString() : selling.toStringAsFixed(2);
      discountController.text =
          disc % 1 == 0 ? disc.toInt().toString() : disc.toStringAsFixed(0);
    } else if (base > 0) {
      sellingPriceController.text =
          base % 1 == 0 ? base.toInt().toString() : base.toStringAsFixed(2);
      discountController.text = '0';
    } else {
      sellingPriceController.text = '';
      discountController.text = '';
    }
    descriptionController.text = productData.description ?? '';
    selectedCategoryId = productData.category?.id;
    networkImageUrls = List<String>.from(productData.images ?? []); // Added strict type-casting
    _image = null; // Clear local image when starting an edit

    _selectableQuantities = productData.selectableQuantities?.map((e) => e.toString()).toList() ?? []; // Prevent erasing quantities on edit
    quantityController.clear();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return MultiBlocProvider(
          providers: [
            // Provide UpdateProductBloc locally to the dialog
            BlocProvider(create: (context) => UpdateProductBloc()),
          ],
          child: StatefulBuilder(
            builder: (context, setStateDialog) {
              return MultiBlocListener(
                listeners: [
                  BlocListener<UpdateProductBloc, UpdateProductState>(
                    listener: (ctx, state) {
                      if (state is UpdateProductLoading) {
                        setStateDialog(() => _isUploading = true);
                      } else {
                        setStateDialog(() => _isUploading = false);
                      }

                      if (state is UpdateProductLoaded) {
                        // Clear form + image
                        setState(() {
                          _image = null;
                          networkImageUrls = null;
                          selectedCategoryId = null;
                          nameController.clear();
                          subNameController.clear();
                          priceController.clear();
                          _selectedUnit = null;
                          sellingPriceController.clear();
                          discountController.clear();
                          descriptionController.clear();
                          _selectableQuantities = [];
                          quantityController.clear();
                        });

                        // Refresh product list
                        context.read<GetAllProductBloc>().add(fetchGetAllProduct(''));

                        // Close dialog
                        Navigator.of(dialogContext).pop();

                        // Show success
                        Utils.showToast('Product updated successfully');
                      } else if (state is UpdateProductError) {
                        Utils.showToast('Failed to update product: ${state.message}');
                      }
                    },
                  ),
                  BlocListener<DeleteImageBloc, DeleteImageState>(
                    listener: (context, state) {
                      if (state is DeleteImageLoaded) {
                        Utils.showToast('Image deleted successfully');
                        context.read<GetAllProductBloc>().add(fetchGetAllProduct(''));
                      } else if (state is DeleteImageError) {
                        Utils.showToast('Failed to delete image: ${state.message}');
                      }
                    },
                  ),
                ],
                child: Builder(
                  builder: (innerContext) {
                    return AlertDialog(
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(_AppConstants.dialogRadius),
                      ),
                      backgroundColor: const Color(0xFFFCF8E8),
                      title: const Text('Edit Product', style: TextStyle(color: Color(0xFF0A0909))),
                      content: _buildAddProductForm(setStateDialog, productData),
                      actions: _buildDialogActions(innerContext, productData),
                    );
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildAddProductForm(StateSetter setStateDialog, [Data? productData]) {
    return SizedBox(
      width: double.maxFinite,
      child: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildTextField(nameController, 'Product Name', 'Required'),
                  SizedBox(height: 12.h),
                  _buildTextField(
                      subNameController, 'Product Sub Name', 'Required'),
                  SizedBox(height: 12.h),

                  // Safe Category Dropdown
                  BlocBuilder<GetAllCategoriesBloc, GetAllCategoriesState>(
                    builder: (context, state) {
                      if (state is GetAllCategoriesLoaded) {
                        // CRITICAL FIX: Ensure the selected ID exists in the items list
                        final bool valueExists = state.categories
                            .any((c) => c.id == selectedCategoryId);

                        return DropdownButtonFormField<String>(
                          value: valueExists ? selectedCategoryId : null,
                          items: state.categories
                              .map((c) => DropdownMenuItem(
                                  value: c.id, child: Text(c.name ?? '')))
                              .toList(),
                          onChanged: (val) {
                            setState(() => selectedCategoryId = val);
                            setStateDialog(() {});
                          },
                          decoration: const InputDecoration(
                              labelText: 'Category',
                              border: OutlineInputBorder()),
                          validator: (v) => v == null ? 'Required' : null,
                        );
                      }
                      return const LinearProgressIndicator();
                    },
                  ),

                  SizedBox(height: 12.h),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: _buildTextField(
                          priceController,
                          'MRP',
                          'Req',
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          prefixText: '₹ ',
                          onChanged: (val) =>
                              _onMrpChanged(val, setStateDialog),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        flex: 2,
                        child: DropdownButtonFormField<String>(
                          value: _selectedUnit,
                          items: _unitOptions.map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                          onChanged: (newValue) {
                            setState(() => _selectedUnit = newValue);
                            setStateDialog(() {});
                          },
                          style: const TextStyle(
                              color: Color(0xFF0A0909), fontSize: 16),
                          decoration: InputDecoration(
                            labelText: 'Unit',
                            labelStyle: TextStyle(color: Colors.grey[700]),
                            border: const OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) =>
                              value == null ? 'Required' : null,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          sellingPriceController,
                          'Selling Price',
                          'Req',
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          prefixText: '₹ ',
                          onChanged: (val) =>
                              _onSellingPriceChanged(val, setStateDialog),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Req';
                            }
                            final selling = double.tryParse(value.trim());
                            final base =
                                double.tryParse(priceController.text.trim());
                            if (selling == null || selling < 0) {
                              return 'Invalid';
                            }
                            if (base != null && selling > base) {
                              return 'Must be ≤ MRP';
                            }
                            return null;
                          },
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: _buildTextField(
                          discountController,
                          'Discount (%)',
                          '',
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          suffixText: '%',
                          onChanged: (val) =>
                              _onDiscountChanged(val, setStateDialog),
                          validator: (value) {
                            if (value != null && value.trim().isNotEmpty) {
                              final disc = double.tryParse(value.trim());
                              if (disc == null || disc < 0 || disc > 100) {
                                return '0 - 100%';
                              }
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  Builder(
                    builder: (context) {
                      final base =
                          double.tryParse(priceController.text.trim()) ?? 0.0;
                      final selling =
                          double.tryParse(sellingPriceController.text.trim()) ??
                              0.0;
                      if (base > 0 && selling > 0 && selling <= base) {
                        final diff = base - selling;
                        final percent = ((diff / base) * 100).round();
                        if (percent > 0) {
                          return Padding(
                            padding: EdgeInsets.only(top: 8.h, bottom: 2.h),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 10.w, vertical: 6.h),
                              decoration: BoxDecoration(
                                color: Colors.green.shade50,
                                borderRadius: BorderRadius.circular(6.r),
                                border:
                                    Border.all(color: Colors.green.shade300),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.local_offer,
                                      size: 15.sp, color: Colors.green[800]),
                                  SizedBox(width: 6.w),
                                  Text(
                                    '$percent% OFF • Save ₹${diff % 1 == 0 ? diff.toInt() : diff.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green[800],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        } else {
                          return Padding(
                            padding: EdgeInsets.only(top: 6.h, bottom: 2.h),
                            child: Row(
                              children: [
                                Icon(Icons.info_outline,
                                    size: 14.sp, color: Colors.grey[600]),
                                SizedBox(width: 4.w),
                                Text(
                                  'No Discount (0% OFF)',
                                  style: TextStyle(
                                      fontSize: 11.sp,
                                      color: Colors.grey[700]),
                                ),
                              ],
                            ),
                          );
                        }
                      }
                      return const SizedBox.shrink();
                    },
                  ),

                  // --- NEW SELECTABLE QUANTITY SECTION ---
                  SizedBox(height: 12.h),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: quantityController,
                          style: const TextStyle(color: Color(0xFF0A0909)),
                          decoration: InputDecoration(
                            labelText: 'Selectable Quantity (e.g. 1 kg)',
                            labelStyle: TextStyle(color: Colors.grey[700]),
                            border: const OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Container(
                        decoration: BoxDecoration(
                          color: _AppConstants.buttonColor,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.grey),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.add),
                          color: Colors.black,
                          onPressed: () {
                            if (quantityController.text.trim().isNotEmpty) {
                              setStateDialog(() {
                                _selectableQuantities
                                    .add(quantityController.text.trim());
                                quantityController.clear();
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  if (_selectableQuantities.isNotEmpty) ...[
                    SizedBox(height: 8.h),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(4)),
                      child: Wrap(
                        spacing: 8.0,
                        runSpacing: 4.0,
                        children:
                            _selectableQuantities.asMap().entries.map((entry) {
                          int idx = entry.key;
                          String qty = entry.value;
                          return Chip(
                            label: Text(qty, style: TextStyle(fontSize: 12.sp)),
                            backgroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                                side: BorderSide(color: Colors.grey.shade400)),
                            deleteIcon: const Icon(Icons.cancel,
                                size: 18, color: Colors.red),
                            onDeleted: () {
                              setStateDialog(() {
                                _selectableQuantities.removeAt(idx);
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                  // ---------------------------------------

                  SizedBox(height: 12.h),
                  _buildTextField(
                      descriptionController, 'Description', 'Required',
                      maxLines: 3),
                  SizedBox(height: 16.h),

                  // Image Picker Button
                  ElevatedButton.icon(
                    onPressed: () async {
                      await _pickImage();
                      setStateDialog(
                          () {}); // Now this works because setStateDialog is passed
                    },
                    icon: const Icon(Icons.add_a_photo),
                    label: Text(
                        _image == null ? "Pick Image" : "Change New Image"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _AppConstants.buttonColor,
                      minimumSize: Size(double.infinity, 40.h),
                    ),
                  ),

                  // --- IMAGE LIST SECTION ---
                  if (_image != null ||
                      (networkImageUrls != null &&
                          networkImageUrls!.isNotEmpty)) ...[
                    SizedBox(height: 12.h),
                    SizedBox(
                      height: 100.h,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: (networkImageUrls?.length ?? 0) +
                            (_image != null ? 1 : 0),
                        separatorBuilder: (context, index) =>
                            SizedBox(width: 8.w),
                        itemBuilder: (context, index) {
                          if (_image != null && index == 0) {
                            return _buildImageItem(
                                Image.file(_image!, fit: BoxFit.cover), "New", () {
                              setStateDialog(() {
                                _image = null;
                              });
                            });
                          }
                          final netIndex = _image != null ? index - 1 : index;
                          return _buildImageItem(
                              Image.network(networkImageUrls![netIndex], // This is imageUrl
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      const Icon(Icons.error)),
                              "Existing", () {
                            // This is in edit mode, so productData is not null.
                            if (productData != null) {
                              final imageUrlToDelete = networkImageUrls![netIndex];
                              _showDeleteImageConfirmationDialog(
                                context,
                                productData.id!,
                                imageUrlToDelete,
                                () {
                                  // onConfirm: remove from local list
                                  setStateDialog(() {
                                    networkImageUrls!.remove(imageUrlToDelete);
                                  });
                                },
                              );
                            }
                          });
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImageItem(Widget imageWidget, String label, VoidCallback onRemove) {
    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: Container(
                  width: 100.w,
                  color: Colors.grey[200],
                  child: imageWidget,
                ),
              ),
              Positioned(
                top: 4.h,
                right: 4.w,
                child: GestureDetector(
                  onTap: onRemove,
                  child: Container(
                    padding: EdgeInsets.all(2.w),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black54,
                    ),
                    child: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 14.sp,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          label,
          style: TextStyle(fontSize: 10.sp, color: Colors.grey[700]),
        ),
      ],
    );
  }

  Widget _buildTextField(
      TextEditingController controller, String label, String validationMsg,
      {int maxLines = 1,
      TextInputType keyboardType = TextInputType.multiline,
      ValueChanged<String>? onChanged,
      FormFieldValidator<String>? validator,
      String? prefixText,
      String? suffixText}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      onChanged: onChanged,
      style: const TextStyle(color: Color(0xFF0A0909)),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey[700]),
        prefixText: prefixText,
        suffixText: suffixText,
        border: const OutlineInputBorder(),
        filled: true,
        fillColor: Colors.white,
      ),
      validator: validator ??
          (value) =>
              value == null || value.trim().isEmpty ? validationMsg : null,
    );
  }

  List<Widget> _buildDialogActions(BuildContext context, [Data? productData]) {
    return [
      TextButton(
        onPressed: () {
          Navigator.of(context).pop();

          // Clear form state on cancel
          setState(() {
            _image = null;
            selectedCategoryId = null;
            nameController.clear();
            subNameController.clear();
            descriptionController.clear();
            priceController.clear();
            _selectedUnit = null;
            sellingPriceController.clear();
            discountController.clear();
            _isUploading = false;
            quantityController.clear();
          });
        },
        child: const Text(
          'Cancel',
          style: TextStyle(color: Colors.blue),
          semanticsLabel: 'Cancel dialog',
        ),
      ),
      ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFFF1C5),
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_AppConstants.dialogRadius),
          ),
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
        ),
        onPressed: _isUploading
            ? null
            : () {
                if (!_formKey.currentState!.validate() ||
                    selectedCategoryId == null) {
                  return;
                }

                if (productData == null) {
                  // Creating a new product
                  if (_image == null) {
                    Utils.showToast('Please select an image for the new product');
                    return;
                  }
                  context.read<CreateProductBloc>().add(
                        fetchCreateProduct(
                          productName: nameController.text.trim(),
                          productSubName: subNameController.text.trim(),
                          productDescription: descriptionController.text.trim(),
                          categoryId: selectedCategoryId!,
                          price: priceController.text.trim(),
                          unit: _selectedUnit!,
                          imageFile: _image!,
                          discountPercentage: _calculateDiscountPercentage(),
                          selectableQuantities: _selectableQuantities,
                        ),
                      );
                } else {
                  // Editing an existing product
                  // Use the UpdateProductBloc from the dialog's context
                  context.read<UpdateProductBloc>().add(FetchUpdateProduct(
                        productId: productData.id!,
                        productName: nameController.text.trim(),
                        productSubName: subNameController.text.trim(),
                        productDescription: descriptionController.text.trim(),
                        price: priceController.text.trim(),
                        unit: _selectedUnit!,
                        categoryId: selectedCategoryId!,
                        discountPercentage: _calculateDiscountPercentage(),
                        imageFile: <dynamic>[
                          if (_image != null) _image,
                          if (networkImageUrls != null) ...networkImageUrls!
                        ],
                        selectableQuantities: _selectableQuantities,
                      ));
                }
              },
        child: _isUploading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text(
                'Save',
                semanticsLabel: 'Save product button',
              ),
      ),
    ];
  }

  void _showDeleteConfirmationDialog(BuildContext context, Data product) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFCF8E8),
          title: const Text('Delete Product', style: TextStyle(color: Color(0xFF0A0909))),
          content: Text('Are you sure you want to delete "${product.name}"?', style: const TextStyle(color: Colors.black87)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel', style: TextStyle(color: Colors.blue)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                // Trigger the delete product event
                context.read<DeleteProductBloc>().add(FetchDeleteProduct(productId: product.id!));
              },
              child: const Text('Delete', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteImageConfirmationDialog(
    BuildContext dialogContext, // Pass the dialog's context
    String productId,
    String imageUrl,
    VoidCallback onConfirm,
  ) {
    showDialog(
      context: dialogContext,
      builder: (BuildContext alertContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFCF8E8),
          title: const Text('Delete Image?', style: TextStyle(color: Color(0xFF0A0909))),
          content: const Text(
            'This action cannot be undone. Are you sure you want to delete this image permanently?',
            style: TextStyle(color: Colors.black87),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(alertContext).pop(),
              child: const Text('Cancel', style: TextStyle(color: Colors.blue)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                // Use the dialog's context to read the bloc
                dialogContext.read<DeleteImageBloc>().add(
                      FetchDeleteImage(productId: productId, imageUrl: imageUrl),
                    );
                onConfirm(); // Update UI locally
                Navigator.of(alertContext).pop(); // Close the alert
              },
              child: const Text('Delete', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _exportProductsToExcel() async {
    final productState = context.read<GetAllProductBloc>().state;
    if (productState is! GetAllProductLoaded ||
        (productState.getAllProduct.data == null ||
            productState.getAllProduct.data!.isEmpty)) {
      Utils.showToast('No products available to export');
      return;
    }

    final products = productState.getAllProduct.data!;

    // ValueNotifier to update progress without rebuilding the whole screen
    final ValueNotifier<double> progressNotifier = ValueNotifier<double>(0.0);
    final ValueNotifier<String> statusNotifier =
        ValueNotifier<String>('Preparing products for export...');

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return PopScope(
          canPop: false,
          child: AlertDialog(
            backgroundColor: const Color(0xFF1E1E1E),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(_AppConstants.dialogRadius),
            ),
            title: Row(
              children: [
                const Icon(Icons.table_chart_rounded, color: Colors.green),
                SizedBox(width: 10.w),
                Text(
                  'Exporting Excel',
                  style: TextStyle(
                    color: _AppConstants.textColor,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ValueListenableBuilder<String>(
                  valueListenable: statusNotifier,
                  builder: (context, status, _) {
                    return Text(
                      status,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13.sp,
                      ),
                    );
                  },
                ),
                SizedBox(height: 16.h),
                ValueListenableBuilder<double>(
                  valueListenable: progressNotifier,
                  builder: (context, progress, _) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4.r),
                          child: LinearProgressIndicator(
                            value: progress > 0 ? progress : null,
                            backgroundColor: Colors.white24,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors.green),
                            minHeight: 8.h,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        if (progress > 0)
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              '${(progress * 100).toInt()}%',
                              style: TextStyle(
                                color: _AppConstants.primaryColor,
                                fontSize: 12.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );

    try {
      final File? exportedFile =
          await ProductExcelExportService.exportProductsToExcel(
        products: products,
        onProgress: (current, total, message) {
          progressNotifier.value = total > 0 ? (current / total) : 0.0;
          statusNotifier.value = message;
        },
      );

      // Dismiss dialog
      if (mounted && Navigator.of(context, rootNavigator: true).canPop()) {
        Navigator.of(context, rootNavigator: true).pop();
      }

      if (exportedFile != null && mounted) {
        // Automatically open the exported Excel file
        await ProductExcelExportService.openExcelFile(exportedFile.path);

        if (mounted) {
          Utils.showToast('Excel exported successfully (${products.length} products)!');
        }
      }
    } catch (e) {
      if (mounted && Navigator.of(context, rootNavigator: true).canPop()) {
        Navigator.of(context, rootNavigator: true).pop();
      }

      if (mounted) {
        Utils.showToast('Failed to export Excel: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DeleteProductBloc, DeleteProductState>(
      listener: (context, state) {
        if (state is DeleteProductLoaded) {
          Utils.showToast('Product deleted successfully');
          // Refresh list
          context.read<GetAllProductBloc>().add(fetchGetAllProduct(''));
        } else if (state is DeleteProductError) {
          Utils.showToast('Failed to delete product: ${state.message}');
        }
      },
      child: Scaffold(
        backgroundColor: _AppConstants.backgroundColor,
        body: SafeArea(
          child: ResponsiveBody(
            maxWidth: 1120,
            child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 20.h),
                // _buildAppBar(),
                SizedBox(height: 24.h),
                _buildSearchBar(),
                SizedBox(height: 24.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Export Excel Button
                    GestureDetector(
                      onTap: _exportProductsToExcel,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 14.w, vertical: 8.h),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1B5E20),
                          borderRadius: BorderRadius.circular(24.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 4.r,
                              offset: Offset(0, 2.h),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.file_download_outlined,
                                color: Colors.white, size: 20.w),
                            SizedBox(width: 6.w),
                            Text(
                              'Export Excel',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13.sp,
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w600,
                              ),
                              semanticsLabel: 'Export products to excel button',
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Add Products Button
                    GestureDetector(
                      onTap: () => _showAddProductDialog(context),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 14.w, vertical: 8.h),
                        decoration: BoxDecoration(
                          color: _AppConstants.primaryColor,
                          borderRadius: BorderRadius.circular(24.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 4.r,
                              offset: Offset(0, 2.h),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add_circle_outline_outlined,
                                color: Colors.black, size: 20.w),
                            SizedBox(width: 8.w),
                            Text(
                              'Add Products',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 14.sp,
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w600,
                              ),
                              semanticsLabel: 'Add products button',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                Expanded(child: _buildCategorizedProductList()),
              ],
            ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: _AppConstants.textColor,
        fontSize: 20.sp,
        fontWeight: FontWeight.bold,
        fontFamily: 'Poppins',
      ),
    );
  }

  Widget _buildAppBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        badges.Badge(
          badgeContent:
              Text('3', style: TextStyle(color: Colors.white, fontSize: 10.sp)),
          badgeStyle: badges.BadgeStyle(
            badgeColor: _AppConstants.accentColor,
            padding: EdgeInsets.all(6.w),
          ),
          child:
              SvgPicture.asset('assets/Group.svg', width: 24.w, height: 24.h),
        ),
        SizedBox(width: 24.w),
        SvgPicture.asset('assets/Group 6918.svg', width: 24.w, height: 24.h),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Row(
      children: [
        // Icon(Icons.search, color: _AppConstants.textColor.withOpacity(0.57)),
        SizedBox(width: 8.w),
        Expanded(
          child: TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() {
                _searchQuery = value.toLowerCase();
              });
            },
            style: TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: "Search products...",
              hintStyle: TextStyle(color: const Color(0x91FCF8E8)),
              enabledBorder: OutlineInputBorder(
                borderSide:
                    BorderSide(color: const Color(0xFFFCF8E8), width: 2),
                borderRadius: BorderRadius.circular(10),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide:
                    BorderSide(color: const Color(0xFFFCF8E8), width: 2),
                borderRadius: BorderRadius.circular(10),
              ),
              prefixIcon:
                  Icon(Icons.search, color: Colors.white54, size: 20.sp),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategorizedProductList() {
    return BlocBuilder<GetAllCategoriesBloc, GetAllCategoriesState>(
      builder: (context, categoryState) {
        if (categoryState is GetAllCategoriesLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (categoryState is GetAllCategoriesError) {
          return const Center(
            child: Text(
              'Failed to load categories',
              style: TextStyle(color: Colors.white),
            ),
          );
        }

        if (categoryState is GetAllCategoriesLoaded) {
          final categories = categoryState.categories;

          return BlocBuilder<GetAllProductBloc, GetAllProductState>(
            builder: (context, productState) {
              if (productState is GetAllProductLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (productState is GetAllProductError) {
                return const Center(
                  child: Text(
                    'Failed to load products',
                    style: TextStyle(color: Colors.white),
                  ),
                );
              }

              if (productState is GetAllProductLoaded) {
                final allProducts = productState.getAllProduct.data ?? [];

                return ListView.builder(
                  padding: EdgeInsets.only(bottom: 16.h),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];

                    final categoryProducts = allProducts.where((p) {
                      if (p.category?.id != category.id) return false;

                      if (_searchQuery.isEmpty) return true;

                      final matchesName =
                          (p.name?.toLowerCase() ?? '').contains(_searchQuery);
                      final matchesSubName = (p.subName?.toLowerCase() ?? '')
                          .contains(_searchQuery);
                      final matchesCategory =
                          (category.name?.toLowerCase() ?? '')
                              .contains(_searchQuery);

                      return matchesName || matchesSubName || matchesCategory;
                    }).toList();

                    if (categoryProducts.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          child: _buildSectionTitle(
                            category.name ?? 'Unnamed Category',
                          ),
                        ),

                        /// 👇 GridView for products
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: categoryProducts.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: Responsive.gridColumns(context),
                            crossAxisSpacing: 12.w,
                            mainAxisSpacing: 12.h,
                            mainAxisExtent: 295,
                          ),
                          itemBuilder: (context, i) {
                            final product = categoryProducts[i];
                            return _ProductCard(
                              product: product,
                              onEdit: () =>
                                  _showEditProductDialog(context, product),
                              onDelete: () =>
                                  _showDeleteConfirmationDialog(context, product),
                            );
                          },
                        ),
                      ],
                    );
                  },
                );
              }

              return const SizedBox.shrink();
            },
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
//   Widget _buildProductList(List<Data> products) {
//     final isTablet = MediaQuery.of(context).size.width > 600;
//     final height = isTablet ? 280.0 : _AppConstants.cardHeight.h;

//     return SizedBox(
//       height: height,
//       child: ListView.builder(
//         scrollDirection: Axis.horizontal,
//         itemCount: products.length,
//         itemBuilder: (context, index) {
//           final product = products[index];
//           return Padding(
//             padding: EdgeInsets.only(left: index == 0 ? 0 : 12.w, right: 12.w),
//             child: _ProductCard(
//                 product: product,
//                 onEdit: () => _showEditProductDialog(context, product)),
//           );
//         },
//       ),
//     );
//   }
}

class _ProductCard extends StatelessWidget {
  final Data product; // Use the actual model
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ProductCard({required this.product, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;
    final cardWidth = isTablet ? 200.0 : _AppConstants.cardWidth.w;
    final cardHeight = isTablet ? 280.0 : _AppConstants.cardHeight.h;
    final imageHeight = isTablet ? 150.0 : 150.h;

    final imageUrl =
        (product.images?.isNotEmpty ?? false) ? product.images![0] : '';
    final discountPercentage = product.discountPercentage ?? 0;
    final basePrice = product.basePrice ?? 0;
    final discountedPrice = basePrice - (basePrice * discountPercentage / 100);

    return Container(
      height: cardHeight,
      width: cardWidth,
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: const [
          BoxShadow(
            color: _AppConstants.cardShadowColor,
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 12.h),
          Expanded(
            child: Stack(
              children: [
                Container(
                  height: imageHeight,
                  width: double.infinity,
                  margin: EdgeInsets.symmetric(horizontal: 8.w),
                  decoration: BoxDecoration(
                    color: _AppConstants.textColor,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10.r), // Use imageUrl
                    child: imageUrl.isNotEmpty
                        ? Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.image_not_supported),
                          )
                        : const Icon(Icons.image_not_supported),
                  ),
                ),
                Positioned(
                  bottom: 10.h,
                  left: 16.w,
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: _AppConstants.accentColor,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    child: Text(
                      'ACTIVE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    product.name ?? 'Unnamed Product',
                    style: TextStyle(
                      color: _AppConstants.textColor,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                // SizedBox(width: 8.w),
                IconButton(
                  icon: SvgPicture.asset(
                    'assets/product note.svg',
                    colorFilter: const ColorFilter.mode(_AppConstants.buttonColor, BlendMode.srcIn), // Fixed deprecated color parameter
                    width: 16.w,
                    semanticsLabel: 'Edit product icon',
                  ),
                  onPressed: onEdit,
                ),
              
              ],
            ),
          ),
          SizedBox(height: 8.h),
          // Padding(
          //   padding: EdgeInsets.symmetric(horizontal: 12.w),
          //   child: Row(
          //     children: List.generate(5, (index) {
          //       // Placeholder for rating
          //       return Icon(
          //         index < 4 ? Icons.star : Icons.star_border,
          //         color: const Color(0xFFFFD500),
          //         size: 16.w,
          //       );
          //     }),
          //   ),
          // ),
          // SizedBox(height: 8.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Row(
              children: [
                Text(
                  '₹${discountedPrice.toStringAsFixed(0)}',
                  style: TextStyle(
                    color: _AppConstants.textColor,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(width: 8.w),
                Text(
                  'MRP ₹${basePrice.toStringAsFixed(0)}',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12.sp,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 0.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  discountPercentage > 0
                      ? '${discountPercentage.toStringAsFixed(0)}% OFF'
                      : '',
                  style: TextStyle(
                    color: _AppConstants.accentColor,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                  IconButton(
                  icon: Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                    size: 20.w,
                  ),
                  onPressed: onDelete,
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
        ],
      ),
    );
  }
}
