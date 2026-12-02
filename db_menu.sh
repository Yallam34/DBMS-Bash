database_menu()
{
    while true
    do
        echo "========== Database Menu =========="
        echo "1. Create Table"
        echo "2. List Tables"
        echo "3. Drop Table"
        echo "4. Insert Into Table"
        echo "5. Select From Table"
        echo "6. Delete From Table"
        echo "7. Update Table"
        echo "8. Back To Main Menu"

        read -p "Enter your choice: " choice

        case $choice in
            1)
                echo "Create Table selected"
                ;;
            2)
                echo "List Tables selected"
                ;;
            3)
                echo "Drop Table selected"
                ;;
            4)
                echo "Insert Into Table selected"
                ;;
            5)
                echo "Select From Table selected"
                ;;
            6)
                echo "Delete From Table selected"
                ;;
            7)
                echo "Update Table selected"
                ;;
            8)
                break
                ;;
            *)
                echo "Invalid choice!"
                ;;
        esac
    done
}
