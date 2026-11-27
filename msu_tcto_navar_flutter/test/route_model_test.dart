import 'package:flutter_test/flutter_test.dart';
import 'package:msu_tcto_navar_flutter/models/route_model.dart';

void main() {
  test('Accepts canonical route instructions and legacy API responses', () {
    final data = <String, dynamic>{
      'destination_id': 'poi_06',
      'total_distance_meters': 160,
      'estimated_walk_time_minutes': 2,
      'waypoints': [
        {'lat': 5.0388, 'lng': 119.7438},
        {'lat': 5.0391, 'lng': 119.7441},
      ],
      'turn_instructions': ['Head North toward CBAM'],
    };
    expect(RouteModel.fromJson(data).turnInstructions.first, contains('CBAM'));
    data['turn_by_turn_instructions'] = data.remove('turn_instructions');
    expect(RouteModel.fromJson(data).waypoints.length, 2);
    expect(RouteModel.fromJson(data).turnInstructions.first, contains('CBAM'));
  });
}
