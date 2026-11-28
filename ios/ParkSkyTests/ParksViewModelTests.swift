import XCTest
@testable import ParkSky
import ParkSkyCore

@MainActor
final class ParksViewModelTests: XCTestCase {
    func testApplyStarterPopulatesResults() {
        let appModel = AppModel()
        let vm = ParksViewModel(appModel: appModel)
        let yosemite = CuratedParks.starters.first { $0.parkCode == "yose" }!

        vm.applyStarter(yosemite)

        XCTAssertEqual(vm.query, yosemite.fullName)
        XCTAssertEqual(vm.results, [yosemite])
        XCTAssertNil(vm.errorMessage)
    }

    func testCuratedSearchWithoutNPSKey() async {
        let appModel = AppModel()
        let vm = ParksViewModel(appModel: appModel)
        await vm.search(term: "Yosemite")

        XCTAssertFalse(vm.results.isEmpty)
        XCTAssertTrue(vm.results.contains { $0.parkCode == "yose" })
    }
}