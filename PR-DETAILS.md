## Research Submission & Plagiarism Prevention System

### Overview
This PR introduces two smart contracts that create a comprehensive blockchain-based system for academic research submission and originality verification.

### Changes Made

#### 1. Research Registry Contract (`research-registry.clar`)
A 202-line smart contract that manages research submissions with complete metadata tracking.

**Key Features:**
- Submit research with author attribution and timestamps
- Store research metadata including title, abstract, keywords, institution, and department
- Track submission history per author (up to 100 submissions)
- Hash-based lookup for quick verification
- Status management (submitted, verified, etc.)
- Metadata updates for unverified research
- Owner-controlled verification system

**Public Functions:**
- `submit-research` - Register new research with full metadata
- `update-research-status` - Change research status (author/owner only)
- `verify-research` - Mark research as verified (owner only)
- `update-research-metadata` - Update abstract and keywords before verification

**Read-Only Functions:**
- `get-research-by-id` - Retrieve research details
- `get-author-submissions` - Get all submissions by an author
- `get-research-count` - Total research submissions
- `check-hash-exists` - Verify if content hash is registered
- `get-research-by-hash` - Lookup research by content hash
- `is-research-verified` - Check verification status
- `get-research-status` - Get current research status
- `get-submission-timestamp` - Get submission time

#### 2. Plagiarism Proof Contract (`plagiarism-proof-contract.clar`)
A 294-line smart contract focused on originality verification through content hash comparison.

**Key Features:**
- Register content hashes with document metadata
- Perform originality checks against blockchain records
- Track check history for each hash (up to 50 checks)
- Flag suspicious or plagiarized content
- Maintain similar hash relationships (up to 20 per hash)
- Batch registration support (up to 10 hashes)
- Per-submitter hash tracking (up to 100 hashes)

**Public Functions:**
- `register-hash` - Register new content hash
- `check-originality` - Verify if content is original
- `verify-hash` - Mark hash as verified (owner only)
- `flag-hash` - Flag suspicious content (owner only)
- `unflag-hash` - Remove flag (owner only)
- `add-similar-hash` - Link related content hashes (owner only)
- `batch-register-hashes` - Register multiple hashes at once

**Read-Only Functions:**
- `get-hash-info` - Retrieve hash metadata
- `check-hash-registered` - Verify hash registration
- `get-originality-check` - Get check details by ID
- `get-submitter-hashes` - List all hashes by submitter
- `get-hash-check-history` - View all checks for a hash
- `get-similar-hashes` - Get related content hashes
- `is-hash-flagged` - Check if hash is flagged
- `get-total-checks` - Total originality checks performed
- `get-total-hashes` - Total registered hashes
- `is-hash-verified` - Check hash verification status

### Technical Implementation

**Data Structures:**
- Maps for efficient lookup by ID, hash, and principal
- Lists for tracking relationships (submissions, checks, similar hashes)
- Comprehensive error handling with specific error codes
- Block height timestamps for immutable time tracking

**Security Features:**
- Owner-only functions for critical operations
- Author authorization checks for updates
- Prevention of duplicate hash registration
- Verified research cannot be modified
- Input validation for all public functions

### Use Cases Supported
1. Students submitting thesis/dissertations with proof of authorship
2. Institutions verifying research originality
3. Tracking submission history across time
4. Detecting potential plagiarism through hash comparison
5. Maintaining audit trail of all checks and submissions
6. Flagging and managing suspicious content

### Testing
Both contracts pass `clarinet check` with valid Clarity syntax. The system is ready for integration testing and deployment.

### Benefits
- **Immutable Records**: Timestamped proof of submission that cannot be altered
- **Transparent Verification**: Anyone can verify research originality
- **Efficient Lookups**: Multiple indexing strategies for fast queries
- **Scalable Design**: Supports batch operations and large-scale deployments
- **Academic Integrity**: Protects intellectual property and ensures originality

### Next Steps
- Write comprehensive unit tests
- Deploy to testnet for validation
- Create web interface for easy interaction
- Integrate with institutional systems
