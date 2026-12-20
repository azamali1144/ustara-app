import 'models.dart';

/// Actions that are limited by role. Mirrors the permissions table in the
/// feature plan. The server enforces the same rules in firestore.rules and in
/// the server (functions/); the app uses this to hide what a role cannot do.
enum Permission {
  bookOwn,
  manageAllBookings,
  seeAllChairs,
  seeCustomerPhones,
  completeService,
  giveDiscount,
  editOrDeleteAnyBill,
  cashDrawer,
  viewCashDrawer,
  seeOwnEarnings,
  approveRequests,
  editPricesAndRules,
  shopReports,
  profitReports,
  addBarbers,
  manageAllStaff,
}

const Map<Role, Set<Permission>> _grants = {
  Role.customer: {Permission.bookOwn},
  Role.barber: {Permission.completeService, Permission.seeOwnEarnings},
  Role.partner: {
    Permission.manageAllBookings,
    Permission.seeAllChairs,
    Permission.seeCustomerPhones,
    Permission.completeService,
    Permission.giveDiscount,
    Permission.cashDrawer,
    Permission.viewCashDrawer,
    Permission.seeOwnEarnings,
    Permission.shopReports,
    Permission.addBarbers,
  },
  Role.admin: {
    Permission.manageAllBookings,
    Permission.seeAllChairs,
    Permission.seeCustomerPhones,
    Permission.completeService,
    Permission.giveDiscount,
    Permission.editOrDeleteAnyBill,
    Permission.viewCashDrawer,
    Permission.seeOwnEarnings,
    Permission.approveRequests,
    Permission.editPricesAndRules,
    Permission.shopReports,
    Permission.profitReports,
    Permission.addBarbers,
    Permission.manageAllStaff,
  },
};

bool can(Role role, Permission p) => _grants[role]!.contains(p);

/// Result of checking a discount against the giver's limit.
enum DiscountDecision { allowed, needsApproval, notAllowed }

DiscountDecision checkDiscount(Role role, int discount, ShopSettings s) {
  if (discount <= 0) return DiscountDecision.allowed;
  switch (role) {
    case Role.admin:
      return DiscountDecision.allowed;
    case Role.partner:
      return discount <= s.partnerDiscountLimit ? DiscountDecision.allowed : DiscountDecision.needsApproval;
    case Role.barber:
    case Role.customer:
      return DiscountDecision.notAllowed;
  }
}

/// Barbers may cancel their own entry only within a short window; anything
/// older becomes a request.
bool barberCanEditBill({
  required Bill bill,
  required String barberId,
  required DateTime now,
  required ShopSettings s,
}) => bill.barberId == barberId && now.difference(bill.createdAt).inMinutes < s.barberEditWindowMinutes;
