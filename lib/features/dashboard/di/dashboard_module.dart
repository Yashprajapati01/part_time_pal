import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:part_time_pal_2/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:part_time_pal_2/features/dashboard/domain/repositories/dashboard_repository.dart';

/// Dependency injection module for dashboard feature
@module
abstract class DashboardModule {
  @lazySingleton
  DashboardRemoteDataSource dashboardRemoteDataSource(
    FirebaseFirestore firestore,
  ) => DashboardRemoteDataSource(firestore);

  @LazySingleton(as: DashboardRepository)
  DashboardRepositoryImpl dashboardRepository(
    DashboardRemoteDataSource remoteDataSource,
  ) => DashboardRepositoryImpl(remoteDataSource);
}
