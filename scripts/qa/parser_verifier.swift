import Foundation
import RoleForgeCore

@main
struct ParserVerifier {
    static func main() async {
        let verifier = ParserVerifier()
        await verifier.run()
    }

    func run() async {
        print("Starting Parser Verification...")

        // Greenhouse Test
        let greenhouseHTML = """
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
        do {
            let posting = try GreenhouseJobParser().parse(html: greenhouseHTML, urlString: "https://boards.greenhouse.io/test/jobs/1")
            print("✅ Greenhouse: \(posting.company) - \(posting.title)")
        } catch {
            print("❌ Greenhouse Failed: \(error)")
        }

        // Indeed Test
        let indeedHTML = """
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
        do {
            let posting = try IndeedJobParser().parse(html: indeedHTML, urlString: "https://www.indeed.com/viewjob?jk=1")
            print("✅ Indeed: \(posting.company) - \(posting.title)")
        } catch {
            print("❌ Indeed Failed: \(error)")
        }

        // LinkedIn Test
        let linkedinHTML = """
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
        do {
            let posting = try LinkedInJobParser().parse(html: linkedinHTML, urlString: "https://www.linkedin.com/jobs/view/1")
            print("✅ LinkedIn: \(posting.company) - \(posting.title)")
        } catch {
            print("❌ LinkedIn Failed: \(error)")
        }
    }
}
