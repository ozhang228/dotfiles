import random
import string

from main import print_package_report


def random_word() -> str:
    return "".join(random.choices(string.ascii_lowercase, k=8))


def test_package_report_lists_each_failure_with_its_installer_output(capsys) -> None:
    first_id, second_id = random_word(), random_word()
    first_error, second_error = random_word(), random_word()

    print_package_report([(first_id, first_error), (second_id, second_error)])

    report = capsys.readouterr().out
    assert report.index(first_id) < report.index(first_error)
    assert report.index(first_error) < report.index(second_id)
    assert report.index(second_id) < report.index(second_error)
    assert "2 failed" in report


def test_package_report_says_all_installed_without_failures(capsys) -> None:
    print_package_report([])

    assert "All packages installed" in capsys.readouterr().out
