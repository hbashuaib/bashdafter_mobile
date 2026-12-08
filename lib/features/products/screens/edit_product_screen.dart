import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../services/category_service.dart';
import '../services/product_service.dart';
import '../services/unit_service.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';
import '../models/unit_model.dart';
import '../../../core/localization/localization_extension.dart';
import '../../../core/localization/app_formatters.dart';
import '../../../core/localization/app_localized_name.dart';
import '../../../core/widgets/app_form_field_helper.dart';
import '../../../core/utils/api_error_helper.dart';
import '../../../core/utils/api_error_translator.dart';

import 'barcode_scanner_screen.dart';

class EditProductScreen extends StatefulWidget {
  final ProductModel product;
  const EditProductScreen({super.key, required this.product});

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  final nameEnController = TextEditingController();
  final nameArController = TextEditingController();
  final barcodeController = TextEditingController();
  final descriptionController = TextEditingController();
  final costPriceController = TextEditingController();
  final sellingPriceController = TextEditingController();
  final minimumStockController = TextEditingController();

  List<CategoryModel> categories = [];
  List<UnitModel> units = [];
  int? selectedCategory;
  int? selectedUnit;
  DateTime? expiryDate;
  bool isActive = true;
  bool isLoading = true;
  bool isSaving = false;
  bool hasExpiry = false;

  @override
  void initState() {
    super.initState();
    nameEnController.text = widget.product.nameEn;
    nameArController.text = widget.product.nameAr;
    barcodeController.text = widget.product.barcode ?? '';
    descriptionController.text = widget.product.description;
    costPriceController.text = widget.product.costPrice;
    sellingPriceController.text = widget.product.sellingPrice;
    minimumStockController.text = widget.product.minimumStock;
    selectedCategory = widget.product.category;
    selectedUnit = widget.product.unit;
    isActive = widget.product.isActive;
    hasExpiry = widget.product.hasExpiry;

    if (widget.product.expiryDate != null) {
      expiryDate = DateTime.tryParse(widget.product.expiryDate!);
    }

    loadDropdowns();
  }

  Future<void> loadDropdowns() async {
    try {
      final categoryData = await CategoryService().getCategories();
      final unitData = await UnitService().getUnits();

      if (!mounted) return;

      setState(() {
        categories = categoryData;
        units = unitData;
        isLoading = false;
      });
    } catch (e) {
      debugPrint(e.toString());

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.failedToLoadDropdownData)),
      );

      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> updateProduct() async {
    if (nameEnController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.englishNameRequired)));

      return;
    }

    if (selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.pleaseSelectCategory)),
      );

      return;
    }

    if (selectedUnit == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.pleaseSelectUnit)));

      return;
    }

    final costPrice = AppFormatters.parseDouble(costPriceController.text);

    if (costPrice < 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.enterValidCostPrice)));

      return;
    }

    final sellingPrice = AppFormatters.parseDouble(sellingPriceController.text);

    if (sellingPrice <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.enterValidSellingPrice)),
      );

      return;
    }

    final minimumStock = AppFormatters.parseDouble(minimumStockController.text);

    if (minimumStock < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.enterValidMinimumStock)),
      );

      return;
    }

    if (hasExpiry && expiryDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.pleaseSelectExpiryDate)),
      );

      return;
    }

    if (sellingPrice < costPrice) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.sellingPriceCannotBeLessThanCostPrice),
        ),
      );

      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      await ProductService().updateProduct(
        id: widget.product.id,
        categoryId: selectedCategory!,
        unitId: selectedUnit!,
        name: nameEnController.text.trim(),
        nameEn: nameEnController.text.trim(),
        nameAr: nameArController.text.trim(),
        barcode: barcodeController.text.trim().isEmpty
            ? null
            : barcodeController.text.trim(),

        description: descriptionController.text.trim(),
        costPrice: costPrice.toString(),
        sellingPrice: sellingPrice.toString(),
        minimumStock: minimumStock.toString(),
        isActive: isActive,
        hasExpiry: hasExpiry,
        expiryDate: expiryDate?.toIso8601String().split('T').first,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.productUpdatedSuccessfully)),
      );

      Navigator.pop(context, true);
    } on DioException catch (e) {
      String errorMessage = context.l10n.failedToSaveProduct;

      final errorCode = ApiErrorHelper.extractErrorCode(e.response?.data);

      if (errorCode != null) {
        errorMessage = ApiErrorTranslator.translate(context, errorCode);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessage)));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.failedToUpdateProduct)));

      debugPrint(e.toString());
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    nameEnController.dispose();
    nameArController.dispose();
    barcodeController.dispose();
    descriptionController.dispose();
    costPriceController.dispose();
    sellingPriceController.dispose();
    minimumStockController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.editProduct)),

      body: ListView(
        padding: const EdgeInsets.all(16),

        children: [
          TextField(
            controller: nameEnController,
            textDirection: TextDirection.ltr,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: AppFormFieldHelper.decoration(
              context: context,
              label: context.l10n.englishName,
              required: true,
            ),
          ),

          const SizedBox(height: 12),

          TextField(
            controller: nameArController,
            textDirection: TextDirection.rtl,
            textInputAction: TextInputAction.next,
            decoration: AppFormFieldHelper.decoration(
              context: context,
              label: context.l10n.arabicName,
            ),
          ),

          const SizedBox(height: 12),

          TextField(
            controller: barcodeController,
            textDirection: Directionality.of(context),
            keyboardType: TextInputType.number,
            autocorrect: false,
            enableSuggestions: false,

            decoration: AppFormFieldHelper.decoration(
              context: context,
              label: context.l10n.barcodeLabel,
              prefixIcon: const Icon(Icons.qr_code),
              suffixIcon: IconButton(
                icon: const Icon(Icons.camera_alt),

                onPressed: () async {
                  final barcode = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const BarcodeScannerScreen(),
                    ),
                  );

                  if (barcode != null) {
                    barcodeController.text = barcode.toString();
                  }
                },
              ),
            ),
          ),

          const SizedBox(height: 12),

          DropdownButtonFormField<int>(
            initialValue: selectedCategory,
            decoration: AppFormFieldHelper.decoration(
              context: context,
              label: context.l10n.category,
              required: true,
            ),

            items: categories.map((item) {
              return DropdownMenuItem<int>(
                value: item.id,
                child: Text(
                  AppLocalizedName.resolve(
                    context: context,
                    name: item.name,
                    nameEn: item.nameEn,
                    nameAr: item.nameAr,
                  ),
                ),
              );
            }).toList(),

            onChanged: (value) {
              setState(() {
                selectedCategory = value;
              });
            },
          ),

          const SizedBox(height: 12),

          DropdownButtonFormField<int>(
            initialValue: selectedUnit,
            decoration: AppFormFieldHelper.decoration(
              context: context,
              label: context.l10n.unit,
              required: true,
            ),

            items: units.map((item) {
              return DropdownMenuItem<int>(
                value: item.id,
                child: Text(
                  AppLocalizedName.resolve(
                    context: context,
                    name: item.name,
                    nameEn: item.nameEn,
                    nameAr: item.nameAr,
                  ),
                ),
              );
            }).toList(),

            onChanged: (value) {
              setState(() {
                selectedUnit = value;
              });
            },
          ),

          const SizedBox(height: 12),

          TextField(
            controller: costPriceController,
            textDirection: Directionality.of(context),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.next,
            decoration: AppFormFieldHelper.decoration(
              context: context,
              label: context.l10n.costPrice,
              required: true,
            ),
          ),

          const SizedBox(height: 12),

          TextField(
            controller: sellingPriceController,
            textDirection: Directionality.of(context),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.next,
            decoration: AppFormFieldHelper.decoration(
              context: context,
              label: context.l10n.sellingPrice,
              required: true,
            ),
          ),

          const SizedBox(height: 12),

          TextField(
            controller: minimumStockController,
            textDirection: Directionality.of(context),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.next,
            decoration: AppFormFieldHelper.decoration(
              context: context,
              label: context.l10n.minimumStock,
              required: true,
            ),
          ),

          const SizedBox(height: 12),

          SwitchListTile(
            title: Text(context.l10n.hasExpiryDate),
            value: hasExpiry,

            onChanged: (value) {
              setState(() {
                hasExpiry = value;

                if (!value) {
                  expiryDate = null;
                }
              });
            },
          ),

          if (hasExpiry)
            ListTile(
              leading: const Icon(Icons.calendar_month),

              title: Text(
                expiryDate == null
                    ? context.l10n.selectExpiryDate
                    : AppFormatters.date(context, expiryDate!),
              ),

              onTap: () async {
                final selected = await showDatePicker(
                  context: context,
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2100),
                  initialDate: expiryDate ?? DateTime.now(),
                );

                if (selected != null) {
                  setState(() {
                    expiryDate = selected;
                  });
                }
              },
            ),

          const SizedBox(height: 12),

          TextField(
            controller: descriptionController,
            textDirection: Directionality.of(context),
            maxLines: 3,
            textInputAction: TextInputAction.done,

            onSubmitted: (_) {
              if (!isSaving) {
                updateProduct();
              }
            },

            decoration: AppFormFieldHelper.decoration(
              context: context,
              label: context.l10n.description,
            ),
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,

            child: ElevatedButton(
              onPressed: isSaving ? null : updateProduct,

              child: isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(context.l10n.saveChanges),
            ),
          ),

          const SizedBox(height: 100),
        ],
      ),
    );
  }
}
