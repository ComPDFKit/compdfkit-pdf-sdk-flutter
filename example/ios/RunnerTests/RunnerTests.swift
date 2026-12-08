import Flutter
import UIKit
import XCTest
import ComPDFKit

@testable import compdfkit_flutter

/// Captures the handler a plugin registers so tests can drive it with encoded calls.
final class CapturingMessenger: NSObject, FlutterBinaryMessenger {
  var handlers: [String: FlutterBinaryMessageHandler] = [:]

  func send(onChannel channel: String, message: Data?) {}

  func send(onChannel channel: String, message: Data?, binaryReply callback: FlutterBinaryReply? = nil) {}

  func setMessageHandlerOnChannel(
    _ channel: String, binaryMessageHandler handler: FlutterBinaryMessageHandler? = nil
  ) -> FlutterBinaryMessengerConnection {
    handlers[channel] = handler
    return 1
  }

  func cleanUpConnection(_ connection: FlutterBinaryMessengerConnection) {}

  /// Sends `method` to `channel` and returns the decoded reply (value or FlutterError).
  func invoke(_ channel: String, _ method: String, _ arguments: Any?) -> Any? {
    let codec = FlutterStandardMethodCodec.sharedInstance()
    let message = codec.encode(FlutterMethodCall(methodName: method, arguments: arguments))
    var reply: Any?
    let done = XCTestExpectation(description: method)
    handlers[channel]!(message) { data in
      do {
        reply = try codec.decodeEnvelope(data!)
      } catch {
        reply = error
      }
      done.fulfill()
    }
    XCTWaiter().wait(for: [done], timeout: 2)
    return reply
  }
}

final class FakeEditAreaHost: CPDFEditAreaHost {
  var candidate: CPDFEditAreaCandidate?
  var removed = 0

  init(uuid: String, pageIndex: Int?) {
    candidate = CPDFEditAreaCandidate(uuid: uuid, pageIndex: pageIndex, area: NSObject())
  }

  func editingArea() -> CPDFEditAreaCandidate? {
    return candidate
  }

  func remove(_ area: AnyObject) {
    if area === candidate?.area {
      removed += 1
    }
    candidate = nil
  }
}

class RemoveEditAreaHandlerTests: XCTestCase {
  private let channel = "com.compdfkit.flutter.document_remove_edit_area_test"

  private func makeDocument(pages: Int) -> CPDFDocument {
    let document = CPDFDocument()!
    for index in 0..<pages {
      XCTAssertTrue(document.insertPage(CGSize(width: 200, height: 300), at: UInt(index)))
    }
    return document
  }

  private func handlerReply(_ document: CPDFDocument?, _ arguments: [String: Any]) -> Any? {
    let messenger = CapturingMessenger()
    let plugin: CPDFDocumentPlugin
    if let document = document {
      plugin = CPDFDocumentPlugin(document: document, uid: "remove_edit_area_test", binaryMessager: messenger)
    } else {
      plugin = CPDFDocumentPlugin(uid: "remove_edit_area_test", binaryMessager: messenger)
    }
    withExtendedLifetime(plugin) {}
    return messenger.invoke(channel, "remove_edit_area", arguments)
  }

  private func args(_ pageIndex: Int) -> [String: Any] {
    return ["page_index": pageIndex, "uuid": "area-1", "type": "text"]
  }

  func testNegativePageIndexIsRejectedWithoutCrashing() {
    let reply = handlerReply(makeDocument(pages: 3), args(-1))
    XCTAssertEqual((reply as? FlutterError)?.code, "INVALID_ARGUMENT")
  }

  func testOutOfRangePageIndexIsRejected() {
    let reply = handlerReply(makeDocument(pages: 3), args(3))
    XCTAssertEqual((reply as? FlutterError)?.code, "INVALID_ARGUMENT")
  }

  func testMissingDocumentReportsFailure() {
    let reply = handlerReply(nil, args(0))
    XCTAssertEqual((reply as? FlutterError)?.code, "REMOVE_EDIT_AREA_FAIL")
  }

  func testValidNonZeroPageWithoutEditingAreaRepliesFalse() {
    let reply = handlerReply(makeDocument(pages: 3), args(2))
    XCTAssertEqual(reply as? Bool, false)
  }

  func testRemovalOnNonZeroPageRepliesTrue() {
    let host = FakeEditAreaHost(uuid: "area-1", pageIndex: 2)
    let outcome = CPDFEditAreaRemoval.remove(pageIndex: 2, uuid: "area-1", pageCount: 3, host: host)
    XCTAssertEqual(outcome, .removed)
    XCTAssertEqual(CPDFEditAreaRemoval.reply(outcome) as? Bool, true)
    XCTAssertEqual(host.removed, 1)
  }

  func testSameUuidWithUnresolvedPageRepliesFalseWithoutRemoving() {
    let host = FakeEditAreaHost(uuid: "area-1", pageIndex: nil)
    let outcome = CPDFEditAreaRemoval.remove(pageIndex: 2, uuid: "area-1", pageCount: 3, host: host)
    XCTAssertEqual(outcome, .notFound)
    XCTAssertEqual(CPDFEditAreaRemoval.reply(outcome) as? Bool, false)
    XCTAssertEqual(host.removed, 0)
  }

  func testLargePageIndexIsRejected() {
    for page in [4_294_967_296, Int.max, Int.min] {
      let reply = handlerReply(makeDocument(pages: 3), args(page))
      XCTAssertEqual((reply as? FlutterError)?.code, "INVALID_ARGUMENT", "\(page)")
    }
  }

  func testRemovalWithOtherUuidOrPageRepliesFalse() {
    let host = FakeEditAreaHost(uuid: "area-1", pageIndex: 2)
    XCTAssertEqual(
      CPDFEditAreaRemoval.remove(pageIndex: 2, uuid: "other", pageCount: 3, host: host), .notFound)
    XCTAssertEqual(
      CPDFEditAreaRemoval.remove(pageIndex: 1, uuid: "area-1", pageCount: 3, host: host), .notFound)
    XCTAssertEqual(CPDFEditAreaRemoval.reply(.notFound) as? Bool, false)
    XCTAssertEqual(host.removed, 0)
  }
}
