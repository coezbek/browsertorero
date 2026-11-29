#include <gtest/gtest.h>
#include "../app/browser.h"

using namespace std;
using namespace bt;

namespace {
    browser chrome_with(const string& profile_name) {
        browser b{"Google Chrome", "chrome.exe"};
        b.data_path = "C:\\Chrome\\User Data";
        b.profiles.emplace_back(profile_name, "\"%url%\" \"--profile-directory=Profile 3\"", "");
        return b;
    }
}

TEST(Merge, RenamedProfileKeepsItsSettings) {
    vector<browser> old_set{chrome_with("zaitgeist.com")};
    old_set[0].profiles[0].is_hidden = true;
    old_set[0].profiles[0].user_icon_path = "C:\\icon.png";
    old_set[0].profiles[0].rules.emplace_back("zaitgeist");

    vector<browser> new_set{chrome_with("Oezbek-adm@Zai")};
    vector<browser> merged = browser::merge(new_set, old_set);

    ASSERT_EQ(1, merged.size());
    ASSERT_EQ(1, merged[0].profiles.size());
    const browser_profile& p = merged[0].profiles[0];
    EXPECT_EQ("Oezbek-adm@Zai", p.name);
    EXPECT_TRUE(p.is_hidden);
    EXPECT_EQ("C:\\icon.png", p.user_icon_path);
    EXPECT_EQ(1, p.rules.size());
}
