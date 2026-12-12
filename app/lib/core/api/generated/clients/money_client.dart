// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/create_expense_request.dart';
import '../models/expense.dart';
import '../models/fixed_cost.dart';
import '../models/fixed_cost_request.dart';
import '../models/fixed_split.dart';
import '../models/fixed_split_request.dart';
import '../models/money_overview.dart';
import '../models/settlement.dart';
import '../models/settlement_request.dart';
import '../models/update_expense_request.dart';

part 'money_client.g.dart';

@RestApi()
abstract class MoneyClient {
  factory MoneyClient(Dio dio, {String? baseUrl}) = _MoneyClient;

  /// Expenses, fixed costs, balances and how to settle up.
  ///
  /// Everything the Money tab shows, in one call. Before answering, the server books the.
  /// expenses of fixed costs whose period has started (so they also appear without anyone.
  /// opening the app on the 1st). Deleted expenses, fixed costs and settlements are left out.
  /// but stay in `activity`.
  ///
  /// Balances: positive = the member gets money back, negative = the member owes. They always.
  /// add up to zero. `transfers` is the fewest-transfers suggestion that brings everyone to zero.
  /// (largest debtor pays largest creditor, repeat).
  @GET('/money')
  Future<MoneyOverview> getMoney();

  /// Add an expense.
  ///
  /// Split equally between `split_between` (default: everyone present). Leftover cents go to.
  /// the first members by id, so the shares always add up to the amount.
  /// Or set the `shares` by hand (an unequal split).
  @POST('/expenses')
  Future<Expense> createExpense({@Body() required CreateExpenseRequest body});

  /// Edit an expense.
  ///
  /// Replaces the expense (send all fields). Members who have left may stay in it if they were.
  /// already in it. Every edit is logged with the old amount.
  ///
  /// [ifMatch] - The `version` the client last saw. A mismatch answers 409.
  @PUT('/expenses/{expenseId}')
  Future<Expense> updateExpense({
    @Path('expenseId') required String expenseId,
    @Body() required UpdateExpenseRequest body,
    @Header('If-Match') String? ifMatch,
  });

  /// Delete an expense.
  ///
  /// The expense stops counting; it is kept (and logged) for the history.
  ///
  /// [ifMatch] - The `version` the client last saw. A mismatch answers 409.
  @DELETE('/expenses/{expenseId}')
  Future<void> deleteExpense({
    @Path('expenseId') required String expenseId,
    @Header('If-Match') String? ifMatch,
  });

  /// Add a fixed cost (rent, internet, …).
  ///
  /// Fixed costs are not booked as expenses and don't change balances. The flat-wide split.
  /// (`PUT /fixed-split`) divides all active costs together, except costs with.
  /// `split_equally`, which everyone in the flat (away or not) shares equally.
  @POST('/fixed-costs')
  Future<FixedCost> createFixedCost({@Body() required FixedCostRequest body});

  /// Set how the flat splits its fixed costs.
  ///
  /// One split for the whole flat. It divides the monthly sum of all active fixed costs that.
  /// are not `split_equally`. Send `If-Match: 0` when `fixed_split.version` is 0 (never set).
  ///
  /// [ifMatch] - The `version` the client last saw. A mismatch answers 409.
  @PUT('/fixed-split')
  Future<FixedSplit> putFixedSplit({
    @Body() required FixedSplitRequest body,
    @Header('If-Match') String? ifMatch,
  });

  /// Edit, pause or resume a fixed cost.
  ///
  /// Replaces the fixed cost.
  ///
  /// [ifMatch] - The `version` the client last saw. A mismatch answers 409.
  @PUT('/fixed-costs/{fixedCostId}')
  Future<FixedCost> updateFixedCost({
    @Path('fixedCostId') required String fixedCostId,
    @Body() required FixedCostRequest body,
    @Header('If-Match') String? ifMatch,
  });

  /// Delete a fixed cost.
  ///
  /// Soft delete; it stays in the money history.
  ///
  /// [ifMatch] - The `version` the client last saw. A mismatch answers 409.
  @DELETE('/fixed-costs/{fixedCostId}')
  Future<void> deleteFixedCost({
    @Path('fixedCostId') required String fixedCostId,
    @Header('If-Match') String? ifMatch,
  });

  /// Record a payment between two members ("mark as paid").
  ///
  /// Members who have left can still pay or be paid, so old debts can be settled.
  @POST('/settlements')
  Future<Settlement> createSettlement({
    @Body() required SettlementRequest body,
  });

  /// Undo a settlement.
  ///
  /// The settlement stops counting; it is kept (and logged) for the history.
  ///
  /// [ifMatch] - The `version` the client last saw. A mismatch answers 409.
  @DELETE('/settlements/{settlementId}')
  Future<void> deleteSettlement({
    @Path('settlementId') required String settlementId,
    @Header('If-Match') String? ifMatch,
  });
}
