# Note-Taking App - Convergent Evolution

> Started as 'simple markdown notes', now accidentally rebuilding Notion's entire feature set.

## Overview

This project is a blockchain-based note-taking application built on the Stacks blockchain using Clarity smart contracts. What began as a simple markdown note storage system has evolved into a sophisticated content management platform with advanced editing capabilities and self-hosting infrastructure.

## Project Philosophy

This project demonstrates the natural evolution of note-taking applications - starting with simple text storage and gradually incorporating features like WYSIWYG editing, rich content management, and distributed architecture. It's a journey into the complexity that emerges when building "simple" note applications.

## Smart Contracts

### 1. WYSIWYG Editor Rabbit Hole Depth
Measures how deep into ContentEditable hell you've descended before admitting defeat. This contract tracks the complexity metrics of rich text editing implementations, monitoring recursion depth, DOM manipulation counts, and cursor positioning attempts.

**Key Features:**
- Complexity depth tracking
- ContentEditable state management
- Browser compatibility scoring
- Sanity preservation metrics

### 2. Self-Hosting Requirement Creep
Tracks evolution from 'text files' to 'needs Kubernetes cluster with 5 microservices'. This contract monitors the infrastructure complexity growth over time, from simple file storage to full-blown distributed systems.

**Key Features:**
- Infrastructure complexity scoring
- Service dependency tracking
- Deployment configuration management
- Scalability metrics

## Architecture

The system is built on two core smart contracts that work independently:

```
Note-Taking-App-Convergent-Evolution/
├── contracts/
│   ├── wysiwyg-editor-rabbit-hole-depth.clar
│   └── self-hosting-requirement-creep.clar
├── tests/
├── settings/
└── package.json
```

## Technical Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Testing Framework**: Clarinet
- **Version Control**: Git/GitHub

## Getting Started

### Prerequisites

- Clarinet installed ([Installation Guide](https://docs.hiro.so/clarinet))
- Node.js and npm
- Git

### Installation

1. Clone the repository:
```bash
git clone https://github.com/egisaba22-del/Note-Taking-App-Convergent-Evolution.git
cd Note-Taking-App-Convergent-Evolution
```

2. Install dependencies:
```bash
npm install
```

3. Check contract syntax:
```bash
clarinet check
```

4. Run tests:
```bash
clarinet test
```

## Development

### Adding New Contracts

```bash
clarinet contract new <contract-name>
```

### Testing

Run the test suite:
```bash
clarinet test
```

### Local Development

Start a local development environment:
```bash
clarinet integrate
```

## Contract Interactions

### WYSIWYG Editor Depth Tracking

Track your descent into ContentEditable complexity:
```clarity
(contract-call? .wysiwyg-editor-rabbit-hole-depth record-depth-level u5)
```

### Self-Hosting Infrastructure Tracking

Monitor your infrastructure growth:
```clarity
(contract-call? .self-hosting-requirement-creep add-service "kubernetes")
```

## Use Cases

1. **Development Teams**: Track technical debt and complexity growth
2. **Project Managers**: Monitor feature creep and scope expansion
3. **Educators**: Demonstrate software evolution patterns
4. **Researchers**: Study emergent complexity in software systems

## The Journey

### Phase 1: Simple Text Files
Just storing plain text notes. Simple, elegant, efficient.

### Phase 2: Markdown Support
Adding formatting. Still manageable. Just a parser, right?

### Phase 3: WYSIWYG Editor
"Let's make it user-friendly." Enter ContentEditable hell.

### Phase 4: Self-Hosting Infrastructure
"We need control." Now maintaining a Kubernetes cluster.

### Phase 5: Full Platform
Accidentally built Notion. Send help.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## Lessons Learned

- Feature creep is real and inevitable
- "Simple" note-taking apps are never simple
- ContentEditable is a gateway drug to madness
- Infrastructure scales faster than expected
- Every developer reinvents Notion eventually

## License

This project is open source and available under the MIT License.

## Acknowledgments

- To everyone who started with "just a simple note app"
- The ContentEditable specification (we have a complicated relationship)
- Coffee, for making this possible
- Stack Overflow, for keeping us sane

## Contact

Project Maintainer: [@egisaba22-del](https://github.com/egisaba22-del)

---

**Warning**: This project may cause sudden urges to rewrite everything in plain text files. Use with caution.
