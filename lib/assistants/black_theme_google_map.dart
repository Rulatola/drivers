blackThemeGoogleMap( newGoogleMapController) {
  newGoogleMapController.setMapStyle('''
  [
    {
      "elementType": "geometry",
      "stylers": [
        {
          "color": "#242f3e"
        }
      ]
    }
    
    "elementType": "labels.text.fill",
  ]
  ''');
}
