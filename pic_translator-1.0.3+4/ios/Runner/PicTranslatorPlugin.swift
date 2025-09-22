import Flutter
import UIKit

public class PicTranslatorPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "pic_translator", binaryMessenger: registrar.messenger())
    let instance = PicTranslatorPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    // This plugin doesn't need native code since everything is handled in Flutter
    // But we provide this stub for proper plugin registration
    result(FlutterMethodNotImplemented)
  }
}