import '../models/photo.dart';

final photos = List.generate(12,
    (i) => Photo(i == 0 ? 'Dolomites.jpg' : 'Photo_$i.jpg', asset: 'assets/images/p$i.jpg'));
