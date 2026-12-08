import 'package:flutter/material.dart';

import '../localization/localization_extension.dart';

class ApiErrorTranslator {
  static String translate(BuildContext context, String code) {
    switch (code) {
      case 'USERNAME_EXISTS':
        return context.l10n.usernameExists;

      case 'EMAIL_EXISTS':
        return context.l10n.emailExists;

      case 'SHOP_NAME_TOO_SHORT':
        return context.l10n.shopNameTooShort;

      case 'OWNER_NAME_TOO_SHORT':
        return context.l10n.ownerNameTooShort;

      case 'PASSWORD_TOO_SHORT':
        return context.l10n.passwordTooShort;

      case 'OLD_PASSWORD_INCORRECT':
        return context.l10n.oldPasswordIncorrect;

      case 'PASSWORD_SAME_AS_CURRENT':
        return context.l10n.passwordSameAsCurrent;

      case 'SUBSCRIPTION_EXPIRED':
        return context.l10n.subscriptionExpiredLoginMessage;
      
      case 'CUSTOMER_NAME_TOO_SHORT':
        return context.l10n.customerNameTooShort;
      
      case 'ENGLISH_NAME_REQUIRED':
        return context.l10n.englishNameRequired;

      case 'PRODUCT_NAME_TOO_SHORT':
        return context.l10n.productNameTooShort;
      
      case 'PURCHASE_DELETE_NOT_ALLOWED':
        return context.l10n.purchaseDeleteNotAllowed;

      case 'PURCHASE_ITEM_DELETE_NOT_ALLOWED':
        return context.l10n.purchaseItemDeleteNotAllowed;
      
      case 'INVALID_QUANTITY':
        return context.l10n.invalidQuantity;

      case 'INVALID_UNIT_PRICE':
        return context.l10n.invalidUnitPrice;
      
      case 'CUSTOMER_NOT_IN_SHOP':
        return context.l10n.customerNotInShop;

      case 'PAYMENT_DELETE_NOT_ALLOWED':
        return context.l10n.paymentDeleteNotAllowed;

      case 'INVALID_PAYMENT_AMOUNT':
        return context.l10n.invalidPaymentAmount;

      default:
        return code;
    }
  }
}
