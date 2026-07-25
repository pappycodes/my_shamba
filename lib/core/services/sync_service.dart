import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:isar/isar.dart';
import '../../data/local/models/isar_models.dart';

class SyncResult {
  final int syncedAssets;
  final int syncedHarvests;
  final int syncedLedgers;
  final int syncedSupplies;

  const SyncResult({
    this.syncedAssets = 0,
    this.syncedHarvests = 0,
    this.syncedLedgers = 0,
    this.syncedSupplies = 0,
  });

  int get totalSynced => syncedAssets + syncedHarvests + syncedLedgers + syncedSupplies;
}

class SyncService {
  final Isar _isar;
  final FirebaseFirestore _firestore;

  SyncService(this._isar, this._firestore);

  Future<SyncResult> syncLocalChanges() async {
    int syncedAssets = 0;
    int syncedHarvests = 0;
    int syncedLedgers = 0;
    int syncedSupplies = 0;

    try {
      // 1. Sync Assets
      final unsyncedAssets = await _isar.assetIsars.filter().isSyncedEqualTo(false).findAll();
      for (final asset in unsyncedAssets) {
        if (asset.farmId == 'guest') continue;
        try {
          await _firestore
              .collection('farms')
              .doc(asset.farmId)
              .collection('assets')
              .doc(asset.syncId)
              .set({
            'name': asset.name,
            'type': asset.type,
            'createdAt': asset.createdAt,
            'notes': asset.notes,
            if (asset.status != null) 'status': asset.status,
            if (asset.variety != null) ...{
              'variety': asset.variety,
              'isPlanted': asset.isPlanted,
              'isWeeded': asset.isWeeded,
              'isFumigated': asset.isFumigated,
              'isTopDressed': asset.isTopDressed,
              'isPruned': asset.isPruned,
              'isHarvested': asset.isHarvested,
            }
          });

          await _isar.writeTxn(() async {
            asset.isSynced = true;
            await _isar.assetIsars.put(asset);
          });
          syncedAssets++;
        } catch (_) {}
      }

      // 2. Sync Harvests
      final unsyncedHarvests = await _isar.harvestLogIsars.filter().isSyncedEqualTo(false).findAll();
      for (final h in unsyncedHarvests) {
        if (h.farmId == 'guest') continue;
        try {
          await _firestore.collection('harvests').doc(h.syncId).set({
            'farmId': h.farmId,
            'assetId': h.assetId,
            'assetName': h.assetName,
            'quantity': h.quantity,
            'type': h.type,
            'date': h.date,
          });

          await _isar.writeTxn(() async {
            h.isSynced = true;
            await _isar.harvestLogIsars.put(h);
          });
          syncedHarvests++;
        } catch (_) {}
      }

      // 3. Sync Ledger Entries
      final unsyncedLedger = await _isar.ledgerEntryIsars.filter().isSyncedEqualTo(false).findAll();
      for (final l in unsyncedLedger) {
        if (l.farmId == 'guest') continue;
        try {
          await _firestore.collection('farms').doc(l.farmId).collection('ledger').doc(l.syncId).set({
            'category': l.category,
            'amount': l.amount,
            'date': l.date,
            'description': l.description,
            if (l.associatedParty != null) 'associatedParty': l.associatedParty,
          });

          await _isar.writeTxn(() async {
            l.isSynced = true;
            await _isar.ledgerEntryIsars.put(l);
          });
          syncedLedgers++;
        } catch (_) {}
      }

      // 4. Sync Supplies
      final unsyncedSupplies = await _isar.supplyItemIsars.filter().isSyncedEqualTo(false).findAll();
      for (final s in unsyncedSupplies) {
        if (s.farmId == 'guest') continue;
        try {
          await _firestore.collection('farms').doc(s.farmId).collection('supplies').doc(s.syncId).set({
            'name': s.name,
            'category': s.category,
            'quantity': s.quantity,
            'unit': s.unit,
          });

          await _isar.writeTxn(() async {
            s.isSynced = true;
            await _isar.supplyItemIsars.put(s);
          });
          syncedSupplies++;
        } catch (_) {}
      }
    } catch (_) {}

    return SyncResult(
      syncedAssets: syncedAssets,
      syncedHarvests: syncedHarvests,
      syncedLedgers: syncedLedgers,
      syncedSupplies: syncedSupplies,
    );
  }
}
