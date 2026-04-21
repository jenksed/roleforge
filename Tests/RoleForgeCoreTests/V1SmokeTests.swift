import Testing
@testable import RoleForgeCore

@Suite struct V1SmokeTests {
    @Test func greenhouseParserV1Smoke() throws {
        let html = """
        <html>
          <head><title>Test Role at Test Co</title></head>
          <body>
            <div class="opening">
              <a class="company-name">Test Co</a>
              <div class="location">Remote</div>
            </div>
            <div class="content">
              <p>Greenhouse description content.</p>
            </div>
          </body>
        </html>
        """
        let posting = try GreenhouseJobParser().parse(html: html, urlString: "https://boards.greenhouse.io/test/jobs/1")
        #expect(posting.company == "Test Co")
        #expect(posting.title == "Test Role")
    }

    @Test func indeedParserV1Smoke() throws {
        let html = """
        <html>
          <head><title>Indeed Role - City - Indeed.com</title></head>
          <body>
            <h1>Indeed Role</h1>
            <div>Indeed Co</div>
            <h2>Full job description</h2>
            <p>Indeed description content.</p>
          </body>
        </html>
        """
        let posting = try IndeedJobParser().parse(html: html, urlString: "https://www.indeed.com/viewjob?jk=1")
        #expect(posting.company == "Indeed Co")
        #expect(posting.title == "Indeed Role")
    }

    @Test func linkedinParserV1Smoke() throws {
        let html = """
        <html>
          <head>
            <script type="application/ld+json">
            {
              "title": "LinkedIn Role",
              "description": "LinkedIn description content.",
              "hiringOrganization": { "name": "LinkedIn Co" }
            }
            </script>
          </head>
          <body>
            <div class="topcard__flavor-row">LinkedIn Co</div>
            <div class="show-more-less-html__markup">LinkedIn description content.</div>
          </body>
        </html>
        """
        let posting = try LinkedInJobParser().parse(html: html, urlString: "https://www.linkedin.com/jobs/view/1")
        #expect(posting.company == "LinkedIn Co")
        #expect(posting.title == "LinkedIn Role")
    }

    @MainActor
    @Test func firstRunDashboardV1Smoke() {
        let store = AppStore(loadPersistedSnapshot: false)
        #expect(store.personas.isEmpty)
        #expect(store.applications.isEmpty)
    }
}
