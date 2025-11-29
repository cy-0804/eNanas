import 'package:flutter/material.dart';

class EntrepreneurRegistrationPage extends StatelessWidget {
  const EntrepreneurRegistrationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back Button
                Container(
                  width: 40, // width of the square
                  height: 40, // height of the square
                  decoration: BoxDecoration(
                    color: Colors.white, // background color of the square
                    borderRadius: BorderRadius.circular(12), // rounded corners
                    border: Border.all(
                      color: Colors.grey.shade300, // light border color
                      width: 1.5,
                    ),
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero, // remove default padding
                    icon: const Icon(Icons.arrow_back, color: Colors.black),
                    onPressed: () {},
                  ),
                ),

                const SizedBox(height: 8),

                // Page Title
                const Center(
                  child: Text(
                    "Set Up Your Profile",
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                ),

                const SizedBox(height: 24),

                // Profile Image
                Center(
                  child: Stack(
                    children: [
                      // Profile Image
                      ClipOval(
                        child: Image.network(
                          "https://s3-alpha-sig.figma.com/img/75d2/0c8b/a514a28cdd0edd2a15c1f8f9c8467cb0?Expires=1765152000&Key-Pair-Id=APKAQ4GOSFWCW27IBOMQ&Signature=m-OSzrNCAVar3GWqhTJXI2it~Nwn6~E72l9YPLs2~FN6GLqC5dWOeuD8mCLjYPv1VcXdEgN0qCj-L4qOC2KjA87SS5rk0p8qOqOqRjuauoNGAOaVURlnUZoF6bLeA0WH5k9u80malGoeB9Uec3tphuGLyZwAp4J5CdDloOHB~dmxkklwR2ArVAEIKMwY2vHe7AiQ~jEd7aA3KsiX82W5KgOzwVbgRzR92j~WmPk2ihaSafgr187au~eLMdncO8dMIYloaWIsH-nI961q9hF2m8MRbBLwUH-sCNGzJHeNBF0cliyqSSgXtN2oCu6t1uOyLdqyWpBl3P4~0qvVoVgHfg__",
                          width: 120,
                          height: 120,
                          fit: BoxFit.cover,
                        ),
                      ),

                      // Pencil/Edit Icon
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white, // white border behind icon
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: Color(
                                  0xFFF5C857,
                                ), // icon background color
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.edit,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Section: Entrepreneur Biodata
                const Text(
                  "Entrepreneur Biodata",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                _textField("First Name"),
                _textField("Last Name"),
                _textField("Identification Number"),
                _textField("Contact Number"),
                _textField("Address"),
                _dropdown("Choose State"),
                _dropdown("Choose City"),
                _textField("Postcode"),

                const SizedBox(height: 32),

                // Section: Shop Information
                const Text(
                  "Shop Information",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                _textField("Shop Name"),
                _textField("Shop Address"),
                _dropdown("Choose State"),
                _dropdown("Choose City"),
                _textField("Postcode"),

                const SizedBox(height: 32),

                // Section: Social Media
                const Text(
                  "Social Media",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                _textField("Instagram link"),
                _textField("Facebook link"),
                _textField("Tiktok link"),

                const SizedBox(height: 24),

                // Save Button
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF427662),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {},
                    child: const Text(
                      "Save",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- UI Helper Widgets ---

  Widget _textField(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        decoration: InputDecoration(
          hintText: label,
          filled: true,
          fillColor: const Color(0xFFF2F2F2),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _dropdown(String label) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
          const Icon(Icons.keyboard_arrow_down),
        ],
      ),
    );
  }
}
