// Model for the USGS earthquake GeoJSON feed.
// Every field is parsed defensively: the API may omit fields or send null,
// and may return enum-like values (net, magType, status...) not seen before.

import 'dart:convert';

EarthquakeModel earthquakeModelFromJson(String str) =>
    EarthquakeModel.fromJson(json.decode(str));

String earthquakeModelToJson(EarthquakeModel data) =>
    json.encode(data.toJson());

int _toInt(dynamic v, [int fallback = 0]) =>
    v is num ? v.toInt() : (int.tryParse('$v') ?? fallback);

int? _toIntOrNull(dynamic v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');

double _toDouble(dynamic v, [double fallback = 0.0]) =>
    v is num ? v.toDouble() : (double.tryParse('$v') ?? fallback);

double? _toDoubleOrNull(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}');

List<double> _toDoubleList(dynamic v) => v is List
    ? v.map((x) => _toDouble(x)).toList()
    : <double>[];

class EarthquakeModel {
  final String type;
  final Metadata metadata;
  final List<Feature> features;
  final List<double> bbox;

  EarthquakeModel({
    required this.type,
    required this.metadata,
    required this.features,
    required this.bbox,
  });

  factory EarthquakeModel.fromJson(Map<String, dynamic> json) =>
      EarthquakeModel(
        type: json["type"] ?? '',
        metadata: Metadata.fromJson(
            (json["metadata"] as Map<String, dynamic>?) ?? {}),
        features: (json["features"] as List? ?? [])
            .map((x) => Feature.fromJson(x as Map<String, dynamic>))
            .toList(),
        // bbox is omitted by the API when there are no results
        bbox: _toDoubleList(json["bbox"]),
      );

  Map<String, dynamic> toJson() => {
        "type": type,
        "metadata": metadata.toJson(),
        "features": features.map((x) => x.toJson()).toList(),
        "bbox": bbox,
      };
}

class Feature {
  final String type;
  final Properties properties;
  final Geometry geometry;
  final String id;

  Feature({
    required this.type,
    required this.properties,
    required this.geometry,
    required this.id,
  });

  factory Feature.fromJson(Map<String, dynamic> json) => Feature(
        type: json["type"] ?? '',
        properties: Properties.fromJson(
            (json["properties"] as Map<String, dynamic>?) ?? {}),
        geometry: Geometry.fromJson(
            (json["geometry"] as Map<String, dynamic>?) ?? {}),
        id: '${json["id"] ?? ''}',
      );

  Map<String, dynamic> toJson() => {
        "type": type,
        "properties": properties.toJson(),
        "geometry": geometry.toJson(),
        "id": id,
      };
}

class Geometry {
  final String type;
  final List<double> coordinates;

  Geometry({
    required this.type,
    required this.coordinates,
  });

  factory Geometry.fromJson(Map<String, dynamic> json) => Geometry(
        type: json["type"] ?? '',
        coordinates: _toDoubleList(json["coordinates"]),
      );

  Map<String, dynamic> toJson() => {
        "type": type,
        "coordinates": coordinates,
      };
}

class Properties {
  final double mag;
  final String place;
  final int time;
  final int updated;
  final dynamic tz;
  final String url;
  final String detail;
  final int? felt;
  final double? cdi;
  final double? mmi;
  final String? alert;
  final String status;
  final int tsunami;
  final int sig;
  final String net;
  final String code;
  final String ids;
  final String sources;
  final String types;
  final int? nst;
  final double? dmin;
  final double? rms;
  final double? gap;
  final String magType;
  final String type;
  final String title;

  Properties({
    required this.mag,
    required this.place,
    required this.time,
    required this.updated,
    required this.tz,
    required this.url,
    required this.detail,
    required this.felt,
    required this.cdi,
    required this.mmi,
    required this.alert,
    required this.status,
    required this.tsunami,
    required this.sig,
    required this.net,
    required this.code,
    required this.ids,
    required this.sources,
    required this.types,
    required this.nst,
    required this.dmin,
    required this.rms,
    required this.gap,
    required this.magType,
    required this.type,
    required this.title,
  });

  factory Properties.fromJson(Map<String, dynamic> json) => Properties(
        mag: _toDouble(json["mag"]),
        place: json["place"] ?? 'Unknown location',
        time: _toInt(json["time"]),
        updated: _toInt(json["updated"]),
        tz: json["tz"],
        url: json["url"] ?? '',
        detail: json["detail"] ?? '',
        felt: _toIntOrNull(json["felt"]),
        cdi: _toDoubleOrNull(json["cdi"]),
        mmi: _toDoubleOrNull(json["mmi"]),
        alert: json["alert"],
        status: json["status"] ?? '',
        tsunami: _toInt(json["tsunami"]),
        sig: _toInt(json["sig"]),
        net: json["net"] ?? '',
        code: json["code"] ?? '',
        ids: json["ids"] ?? '',
        sources: json["sources"] ?? '',
        types: json["types"] ?? '',
        nst: _toIntOrNull(json["nst"]),
        dmin: _toDoubleOrNull(json["dmin"]),
        rms: _toDoubleOrNull(json["rms"]),
        gap: _toDoubleOrNull(json["gap"]),
        magType: json["magType"] ?? '',
        type: json["type"] ?? '',
        title: json["title"] ?? '',
      );

  Map<String, dynamic> toJson() => {
        "mag": mag,
        "place": place,
        "time": time,
        "updated": updated,
        "tz": tz,
        "url": url,
        "detail": detail,
        "felt": felt,
        "cdi": cdi,
        "mmi": mmi,
        "alert": alert,
        "status": status,
        "tsunami": tsunami,
        "sig": sig,
        "net": net,
        "code": code,
        "ids": ids,
        "sources": sources,
        "types": types,
        "nst": nst,
        "dmin": dmin,
        "rms": rms,
        "gap": gap,
        "magType": magType,
        "type": type,
        "title": title,
      };
}

class Metadata {
  final int generated;
  final String url;
  final String title;
  final int status;
  final String api;
  final int count;

  Metadata({
    required this.generated,
    required this.url,
    required this.title,
    required this.status,
    required this.api,
    required this.count,
  });

  factory Metadata.fromJson(Map<String, dynamic> json) => Metadata(
        generated: _toInt(json["generated"]),
        url: json["url"] ?? '',
        title: json["title"] ?? '',
        status: _toInt(json["status"]),
        api: json["api"] ?? '',
        count: _toInt(json["count"]),
      );

  Map<String, dynamic> toJson() => {
        "generated": generated,
        "url": url,
        "title": title,
        "status": status,
        "api": api,
        "count": count,
      };
}
