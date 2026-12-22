import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:flutter_osm_plugin/flutter_osm_plugin.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watch_store/data/constants.dart';
import 'package:watch_store/data/model/user.dart';
import 'package:watch_store/screens/register/iran_location_picker_page.dart';
import 'package:watch_store/utils/shared_preferences_constants.dart';
import 'package:watch_store/utils/shared_preferences_manager.dart';

part 'register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit() : super(RegisterInitial());
  final Dio _dio = Dio();

Future<void> pickTheLocation({required BuildContext context}) async {
    final value = await Navigator.of(context).push<GeoPoint?>(
      MaterialPageRoute(
        builder: (_) => IranLocationPickerPage(
          title: 'موقعیت مکانی',
          initialPosition: GeoPoint(latitude: 35.6892, longitude: 51.3890),
        ),
      ),
    );

    if (value != null) {
      emit(LocationPickedState(location: value));
    } else {
      emit(ErrorState());
    }
  }

  register({required User user}) async {
    emit(LoadingState());
    print(user.toMap());
    try {
      String? token = SharedPreferencesManager()
          .getString(SharedPreferencesConstants.token);

      _dio.options.headers["Authorization"] = "Bearer $token";
      await _dio
          .post(
        Endpoints.register,
        data: FormData.fromMap(user.toMap()),
      )
          .then((value) {
        print(value.statusCode);
        if (value.statusCode == 201) {
          emit(OkResponseState());
        } else {
          emit(ErrorState());
        }
      });
    } catch (e) {
      print(e.toString());
      emit(ErrorState());
    }
  }
}
