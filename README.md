# Gu King - Vạn Cổ Chi Vương

🐛 **Vạn Cổ Chi Vương** - Battle Royale Game với các sinh vật tiền sử theo triết lý Ngũ Hành.

## 📱 Game Features

- **Battle Royale Mode** - 20 người chơi, sống sót cuối cùng
- **Ngũ Hành System** - 5 tộc với khả năng độc đáo (Kim, Mộc, Hỏa, Thủy, Thổ)
- **Size-Based Eating** - Ăn con nhỏ hơn, tránh con lớn hơn
- **Evolution System** - 5 tier tiến hóa từ Ấu Trùng đến Cổ Vương
- **Mutation System** - 18+ mutations với sức mạnh đặc biệt
- **Dynamic Environment** - Shrinking zone, lightning hazards

## 🎮 How to Play

### Chạy game
```bash
# Clone repository
git clone https://github.com/Eilodon/Gu-King.git
cd Gu-King/gu-king

# Install dependencies
flutter pub get

# Run game
flutter run
```

### Controls
- **Mouse** - Di chuyển nhân vật
- **SPACE** - Phân thân (Split)
- **W** - Bắn mass (Eject)
- **ESC** - Pause game

## 🏛️ Ngũ Hành Factions

| Tộc | Sinh vật | Playstyle | Khắc chế |
|-----|----------|-----------|----------|
| 🐝 **Kim Tộc** | Ong Vàng | Assassin | Mộc Tộc |
| 🐍 **Mộc Tộc** | Rắn Lục | Tank | Thổ Tộc |
| 🐸 **Hỏa Tộc** | Cóc Đỏ | Mage | Kim Tộc |
| 🐛 **Thủy Tộc** | Tằm Xanh | Speed | Hỏa Tộc |
| 🦂 **Thổ Tộc** | Bò Cạp | Defense | Thủy Tộc |

## 📊 Project Structure

```
gu-king/
├── lib/
│   ├── kernel/           # Core game logic
│   │   ├── models/       # Data models
│   │   ├── systems/      # Game systems (BR, Size, Lightning)
│   │   └── logic/        # Game logic
│   ├── van_co_game/      # Vạn Cổ game components
│   │   ├── components/   # Game components
│   │   ├── screens/      # UI screens
│   │   └── ui/           # HUD elements
│   └── view/             # Visual components
├── android/              # Android configuration
├── web/                  # Web configuration
└── docs/                 # Documentation
```

## 🚀 Tech Stack

- **Flutter 3.9.2** - Cross-platform framework
- **Flame Engine 1.34.0** - 2D game engine
- **Dart** - Programming language
- **Riverpod** - State management

## 🎯 Game Status

✅ **Production Ready** - Complete implementation with:
- Full Battle Royale system
- 5 Ngũ Hành factions
- Size-based eating mechanics
- Evolution & mutation systems
- Premium UI/UX design
- Visual effects & particles

## 📈 Development Roadmap

### Phase 1: MVP Launch (Week 1-2)
- [ ] Bug testing & polish
- [ ] Performance optimization
- [ ] Store preparation

### Phase 2: Multiplayer (Week 3-6)
- [ ] Network architecture
- [ ] Server development
- [ ] Real-time sync

### Phase 3: Live Ops (Week 7-10)
- [ ] Analytics integration
- [ ] Leaderboards
- [ ] Monetization

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🎮 Credits

- **Game Design** - Vạn Cổ Chi Vương Team
- **Development** - Flutter/Flame Framework
- **Art Direction** - Ancient Chinese Mythology meets Cyberpunk

---

👑 **Trở thành Cổ Vương - Dominate the Ancient World!**
