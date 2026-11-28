-- 실험용 설정
-- hyprland.lua 맨 끝에서 pcall(require, "test")로 불러온다.
-- 여기서 에러가 나도 메인 설정은 유지되고, 에러는 화면 위 빨간 창으로 뜬다.
--
-- 사용 순서
--   1. 여기에 새 설정을 적고 저장
--   2. hyprctl reload   (이 파일은 저장해도 자동으로 다시 읽지 않는다)
--   3. 동작 확인 + hyprctl configerrors
--   4. 잘 되면 hyprland.lua로 옮기고 이 파일은 다시 비워 둔다
hl.on("window.minimize", function(w, minimize)
    hl.notification.create({
        text = "최소화 요청: " .. tostring(w.title) .. " / " .. tostring(minimize),
        timeout = 3000,
        icon = "ok",
    })
end)

-- 테스트용 로그 (test.lua가 변경되면 알림이 뜸)
-- hl.notification.create({ text = "test.lua 읽힘", timeout = 3000, icon = "ok" })