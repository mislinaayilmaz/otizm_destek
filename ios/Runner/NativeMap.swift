import CoreLocation
import Flutter
import MapKit
import UIKit

// Uygulama içi harita (Apple MapKit): anahtar ve ücret gerektirmez.
//
// Flutter tarafı: lib/frontend/widgets/app_map.dart (görünüm) ve
// lib/backend/services/map_service.dart (yol tarifi, adres, yer arama).

final class NativeMapPlugin: NSObject, FlutterPlugin {
  static func register(with registrar: FlutterPluginRegistrar) {
    registrar.register(
      NativeMapFactory(messenger: registrar.messenger()), withId: "otizm/map")
    let channel = FlutterMethodChannel(
      name: "otizm/map_service", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(NativeMapPlugin(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    switch call.method {
    case "route": route(args, result)
    case "address": address(args, result)
    case "search": search(args, result)
    default: result(FlutterMethodNotImplemented)
    }
  }

  private func route(_ args: [String: Any], _ result: @escaping FlutterResult) {
    guard let from = coordinate(args["from"]), let to = coordinate(args["to"]) else {
      return result(nil)
    }
    let request = MKDirections.Request()
    request.source = MKMapItem(placemark: MKPlacemark(coordinate: from))
    request.destination = MKMapItem(placemark: MKPlacemark(coordinate: to))
    request.transportType = args["walk"] as? Bool == true ? .walking : .automobile
    MKDirections(request: request).calculate { response, error in
      if let error = error { NSLog("Yol tarifi alınamadı: \(error)") }
      guard let route = response?.routes.first else { return result(nil) }
      result([
        "distanceM": route.distance,
        "durationS": route.expectedTravelTime,
        "points": route.polyline.flatCoordinates,
        "steps": route.steps.filter { !$0.instructions.isEmpty }.map {
          ["text": $0.instructions, "distanceM": $0.distance]
        },
      ])
    }
  }

  private func address(_ args: [String: Any], _ result: @escaping FlutterResult) {
    guard let point = coordinate(args["at"]) else { return result(nil) }
    let language = args["language"] as? String ?? "en"
    CLGeocoder().reverseGeocodeLocation(
      CLLocation(latitude: point.latitude, longitude: point.longitude),
      preferredLocale: Locale(identifier: language)
    ) { places, _ in
      guard let place = places?.first else { return result(nil) }
      // Türkçede numara sokaktan sonra, İngilizcede önce yazılır.
      let road = [place.thoroughfare, place.subThoroughfare].compactMap { $0 }
      let street = (language == "tr" ? road : road.reversed()).joined(separator: " ")
      let parts = [street, place.subLocality, place.locality]
        .compactMap { $0 }.filter { !$0.isEmpty }
      result(parts.isEmpty ? place.name : parts.joined(separator: ", "))
    }
  }

  private func search(_ args: [String: Any], _ result: @escaping FlutterResult) {
    let request = MKLocalSearch.Request()
    request.naturalLanguageQuery = args["query"] as? String
    if let near = coordinate(args["near"]) {
      request.region = MKCoordinateRegion(
        center: near, latitudinalMeters: 20_000, longitudinalMeters: 20_000)
    }
    MKLocalSearch(request: request).start { response, _ in
      result(
        (response?.mapItems ?? []).prefix(8).map { item in
          [
            "name": item.name ?? "",
            "address": item.placemark.title ?? "",
            "latitude": item.placemark.coordinate.latitude,
            "longitude": item.placemark.coordinate.longitude,
          ]
        })
    }
  }
}

final class NativeMapFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }

  func create(
    withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?
  ) -> FlutterPlatformView {
    NativeMapView(frame: frame, id: viewId, args: args, messenger: messenger)
  }
}

/// Haritada çocuk, kayıtlı yerler, rota ve istenirse ebeveynin kendi yeri.
final class NativeMapView: NSObject, FlutterPlatformView, MKMapViewDelegate {
  private let map: MKMapView
  private let channel: FlutterMethodChannel

  private let childPin = MKPointAnnotation()
  private var childEmoji = ""
  private var accuracyCircle: MKCircle?
  private var placePins: [MKPointAnnotation] = []
  private var placeCircles: [MKCircle] = []
  private var route: MKPolyline?

  // Son çizilenler: yalnızca değişen kısım yeniden çizilir.
  private var drawnPlaces: NSArray = []
  private var drawnRoute: NSArray = []
  private var fitKey: String?
  private var pendingFit: (points: [CLLocationCoordinate2D], animated: Bool)?

  init(frame: CGRect, id: Int64, args: Any?, messenger: FlutterBinaryMessenger) {
    map = MapView(frame: frame)
    channel = FlutterMethodChannel(name: "otizm/map_\(id)", binaryMessenger: messenger)
    super.init()
    map.delegate = self
    map.isRotateEnabled = false
    map.isPitchEnabled = false
    map.showsCompass = false
    (map as? MapView)?.onResize = { [weak self] in self?.applyFit() }
    map.addGestureRecognizer(
      UITapGestureRecognizer(target: self, action: #selector(tapped(_:))))
    channel.setMethodCallHandler { [weak self] call, result in
      self?.update(call.arguments as? [String: Any] ?? [:])
      result(nil)
    }
    update(args as? [String: Any] ?? [:])
  }

  func view() -> UIView { map }

  @objc private func tapped(_ gesture: UITapGestureRecognizer) {
    let point = map.convert(gesture.location(in: map), toCoordinateFrom: map)
    channel.invokeMethod("tap", arguments: ["lat": point.latitude, "lng": point.longitude])
  }

  private func update(_ args: [String: Any]) {
    let interactive = args["interactive"] as? Bool ?? true
    map.isScrollEnabled = interactive
    map.isZoomEnabled = interactive
    map.showsUserLocation = args["showsUser"] as? Bool ?? false
    updateChild(args["child"] as? [String: Any])
    updatePlaces(args["places"] as? NSArray ?? [])
    updateRoute(args["route"] as? NSArray ?? [])
    updateCamera(args)
  }

  private func updateChild(_ child: [String: Any]?) {
    if let circle = accuracyCircle { map.removeOverlay(circle) }
    accuracyCircle = nil
    guard let child = child, let point = coordinate(child) else {
      return map.removeAnnotation(childPin)
    }
    let emoji = child["emoji"] as? String ?? "🙂"
    if emoji != childEmoji {
      childEmoji = emoji
      map.removeAnnotation(childPin)
    }
    childPin.title = child["name"] as? String
    let isNew = !map.annotations.contains { $0 === childPin }
    if isNew {
      childPin.coordinate = point
      map.addAnnotation(childPin)
    } else {
      UIView.animate(withDuration: 0.3) { self.childPin.coordinate = point }
    }
    if let accuracy = child["accuracyM"] as? Double, accuracy > 15 {
      let circle = MKCircle(center: point, radius: accuracy)
      accuracyCircle = circle
      map.addOverlay(circle, level: .aboveRoads)
    }
  }

  private func updatePlaces(_ places: NSArray) {
    if places == drawnPlaces { return }
    drawnPlaces = places
    map.removeAnnotations(placePins)
    map.removeOverlays(placeCircles)
    placePins = []
    placeCircles = []
    for case let place as [String: Any] in places {
      guard let point = coordinate(place) else { continue }
      let pin = MKPointAnnotation()
      pin.coordinate = point
      pin.title = place["name"] as? String
      placePins.append(pin)
      placeCircles.append(
        MKCircle(center: point, radius: (place["radiusM"] as? NSNumber)?.doubleValue ?? 150))
    }
    map.addOverlays(placeCircles, level: .aboveRoads)
    map.addAnnotations(placePins)
  }

  private func updateRoute(_ flat: NSArray) {
    if flat == drawnRoute { return }
    drawnRoute = flat
    if let old = route { map.removeOverlay(old) }
    route = nil
    let points = coordinates(flat)
    if points.count < 2 { return }
    let line = MKPolyline(coordinates: points, count: points.count)
    route = line
    map.addOverlay(line, level: .aboveRoads)
  }

  /// Ekran yalnızca `fitKey` değişince yeniden ortalanır: ebeveyn haritayı
  /// kaydırmışken her yeni konumda geri atılmasın.
  private func updateCamera(_ args: [String: Any]) {
    guard let key = args["fitKey"] as? String, key != fitKey else { return }
    pendingFit = (coordinates(args["fit"] as? NSArray ?? []), fitKey != nil)
    fitKey = key
    applyFit()
  }

  private func applyFit() {
    guard let fit = pendingFit, !fit.points.isEmpty,
      map.bounds.width > 0, map.bounds.height > 0
    else { return }
    pendingFit = nil
    var rect = MKMapRect.null
    for point in fit.points {
      rect = rect.union(MKMapRect(origin: MKMapPoint(point), size: MKMapSize()))
    }
    // Tek nokta için de çevresi görünsün (en az 400 metre).
    let least = 400 * MKMapPointsPerMeterAtLatitude(fit.points[0].latitude)
    if rect.width < least { rect = rect.insetBy(dx: (rect.width - least) / 2, dy: 0) }
    if rect.height < least { rect = rect.insetBy(dx: 0, dy: (rect.height - least) / 2) }
    let side = min(44, map.bounds.width / 6)
    let vertical = min(44, map.bounds.height / 6)
    map.setVisibleMapRect(
      rect,
      edgePadding: UIEdgeInsets(top: vertical, left: side, bottom: vertical, right: side),
      animated: fit.animated)
  }

  func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
    if let line = overlay as? MKPolyline {
      let renderer = MKPolylineRenderer(polyline: line)
      renderer.strokeColor = NativeMapView.blue
      renderer.lineWidth = 6
      renderer.lineCap = .round
      renderer.lineJoin = .round
      return renderer
    }
    guard let circle = overlay as? MKCircle else { return MKOverlayRenderer(overlay: overlay) }
    let renderer = MKCircleRenderer(circle: circle)
    let color = circle === accuracyCircle ? NativeMapView.blue : NativeMapView.green
    renderer.fillColor = color.withAlphaComponent(0.14)
    renderer.strokeColor = color.withAlphaComponent(0.7)
    renderer.lineWidth = circle === accuracyCircle ? 1 : 2
    return renderer
  }

  func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
    if annotation is MKUserLocation { return nil }
    if annotation === childPin {
      let view =
        map.dequeueReusableAnnotationView(withIdentifier: "child")
        ?? MKAnnotationView(annotation: annotation, reuseIdentifier: "child")
      view.annotation = annotation
      view.image = NativeMapView.badge(childEmoji)
      view.zPriority = .max
      view.displayPriority = .required
      view.accessibilityLabel = childPin.title
      return view
    }
    let view =
      map.dequeueReusableAnnotationView(withIdentifier: "place") as? MKMarkerAnnotationView
      ?? MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: "place")
    view.annotation = annotation
    view.markerTintColor = NativeMapView.green
    view.glyphImage = UIImage(systemName: "house.fill")
    view.displayPriority = .required
    view.titleVisibility = .visible
    return view
  }

  /// Uygulamanın renkleri (`AppColors.primary`, `AppColors.success`).
  private static let blue = UIColor(red: 0.298, green: 0.435, blue: 1, alpha: 1)
  private static let green = UIColor(red: 0.18, green: 0.714, blue: 0.49, alpha: 1)

  /// Beyaz daire içinde çocuğun avatarı.
  private static func badge(_ emoji: String) -> UIImage {
    let size = CGSize(width: 52, height: 52)
    return UIGraphicsImageRenderer(size: size).image { context in
      let circle = CGRect(origin: .zero, size: size).insetBy(dx: 3, dy: 3)
      context.cgContext.setShadow(
        offset: CGSize(width: 0, height: 1), blur: 3,
        color: UIColor.black.withAlphaComponent(0.25).cgColor)
      UIColor.white.setFill()
      UIBezierPath(ovalIn: circle).fill()
      context.cgContext.setShadow(offset: .zero, blur: 0, color: nil)
      blue.setStroke()
      let ring = UIBezierPath(ovalIn: circle.insetBy(dx: 1.5, dy: 1.5))
      ring.lineWidth = 3
      ring.stroke()
      let text = emoji as NSString
      let attributes: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 26)]
      let box = text.size(withAttributes: attributes)
      text.draw(
        at: CGPoint(x: (size.width - box.width) / 2, y: (size.height - box.height) / 2),
        withAttributes: attributes)
    }
  }
}

/// Flutter görünüme boyutunu sonradan verir; harita o zaman ortalanır.
private final class MapView: MKMapView {
  var onResize: (() -> Void)?

  override func layoutSubviews() {
    super.layoutSubviews()
    onResize?()
  }
}

private func coordinate(_ value: Any?) -> CLLocationCoordinate2D? {
  guard let map = value as? [String: Any],
    let lat = (map["lat"] as? NSNumber)?.doubleValue,
    let lng = (map["lng"] as? NSNumber)?.doubleValue
  else { return nil }
  let point = CLLocationCoordinate2D(latitude: lat, longitude: lng)
  return CLLocationCoordinate2DIsValid(point) ? point : nil
}

/// [enlem, boylam, enlem, boylam…]
private func coordinates(_ flat: NSArray) -> [CLLocationCoordinate2D] {
  let numbers = flat.compactMap { ($0 as? NSNumber)?.doubleValue }
  return stride(from: 0, to: numbers.count - 1, by: 2).map {
    CLLocationCoordinate2D(latitude: numbers[$0], longitude: numbers[$0 + 1])
  }
}

extension MKPolyline {
  fileprivate var flatCoordinates: [Double] {
    var points = [CLLocationCoordinate2D](
      repeating: kCLLocationCoordinate2DInvalid, count: pointCount)
    getCoordinates(&points, range: NSRange(location: 0, length: pointCount))
    return points.flatMap { [$0.latitude, $0.longitude] }
  }
}
