<?php

use App\Config\Services;
use CodeIgniter\Events\Events;
use MX\MX_Controller;

/**
 * Settings Controller Class
 * @property settings_model $settings_model settings_model Class
 */
class Settings extends MX_Controller
{
    public function __construct()
    {
        //Call the constructor of MX_Controller
        parent::__construct();

        $this->load->config('settings');
        $this->load->config('links');

        //Make sure that we are logged in
        $this->user->userArea();

        $this->load->library('form_validation');

        $this->load->helper('cookie');
    }

    public function index()
    {
        requirePermission("canUpdateAccountSettings");

        clientLang("nickname_error", "ucp");
        clientLang("location_error", "ucp");
        clientLang("pw_doesnt_match", "ucp");
        clientLang("changes_saved", "ucp");
        clientLang("invalid_pw", "ucp");
        clientLang("nickname_taken", "ucp");
        clientLang("invalid_language", "ucp");

        $this->template->setTitle(lang("settings", "ucp"));

        $settings_data = [
            'nickname' => $this->user->getNickname(),
            'location' => $this->internal_user_model->getLocation(),
            'show_language_chooser' => $this->config->item('show_language_chooser'),
            'userLanguage' => $this->language->getLanguage(),
            "avatar" => $this->user->getAvatar($this->user->getId()),

            "config" => [
                "vote" => $this->config->item('ucp_vote'),
                "donate" => $this->config->item('ucp_donate'),
                "store" => $this->config->item('ucp_store'),
                "settings" => $this->config->item('ucp_settings'),
                "security" => $this->config->item('ucp_security'),
                "teleport" => $this->config->item('ucp_teleport'),
                "admin" => $this->config->item('ucp_admin'),
                "gm" => $this->config->item('ucp_mod')
            ]
        ];

        if ($this->config->item('show_language_chooser')) {
            $settings_data['languages'] = $this->language->getAllLanguages();
        }

        $data = [
            "module" => "default",
            "headline" => breadcrumb([
                            "ucp" => lang("ucp"),
                            "ucp/settings" => lang("settings", "ucp")
            ]),
            "content" => $this->template->loadPage("settings.tpl", $settings_data)
        ];

        $page = $this->template->loadPage("page.tpl", $data);

        //Load the template form
        $this->template->view($page, "modules/ucp/css/ucp.css", "modules/ucp/js/settings.js");
    }

    public function submit()
    {
        if ($this->input->method() !== 'post') {
            show_error('Invalid request', 403);
        }

        $this->form_validation->set_rules('old_password', lang("old_password", "ucp"), 'trim|required|min_length[6]|max_length[16]');
        $this->form_validation->set_rules('new_password', lang("new_password", "ucp"), 'trim|required|min_length[6]|max_length[16]');

        if ($this->form_validation->run() === false) {
            $response = [
                'status'  => 'error',
                'message' => validation_errors()
            ];
            die(json_encode($response));
        }

        $oldPassword = $this->input->post('old_password');
        $newPassword = $this->input->post('new_password');

        // Get the current password
        $currentPassword = $this->user->getPassword();

        // Generate the verifier from the entered old password
        $passwordHash = $this->user->getAccountPassword($this->user->getUsername(), $oldPassword);

        // Check if passwords match
        if (strtoupper($currentPassword) === strtoupper($passwordHash["verifier"])) {
            $this->user->setPassword($newPassword);

            // Invalidate all remember-me tokens on password change
            $this->cms_model->deleteRememberMeTokenByAccount($this->user->getId());

            delete_cookie("fcms_username");
            delete_cookie("fcms_token");
            delete_cookie("fcms_password");

            Services::session()->destroy();

            $response = [
                'status'  => 'success',
                'message' => lang("changes_saved", "ucp")
            ];
        } else {
            $response = [
                'status'  => 'error',
                'message' => lang("invalid_pw", "ucp")
            ];
        }

        die(json_encode($response));
    }

    public function submitInfo()
    {
        $this->load->model("settings_model");

        // Gather the values

        $nickname = $this->input->post("nickname");
        $location = $this->input->post("location");

        if (!is_string($nickname) || !is_string($location)) {
            die("4");
        }

        // A location longer than the column is always invalid; the old
        // "&& !ctype_alpha()" only rejected long *non alphabetic* strings
        // and let everything else through to the database.
        if (strlen($location) > 32) {
            die(lang("location_error", "ucp"));
        }

        // Update sanitization according to CMS standards.
        $values = [
            'nickname' => $this->template->format($nickname),
            'location' => $this->template->format($location),
        ];

        // Change language
        if ($this->config->item('show_language_chooser')) {
            $values['language'] = $this->input->post("language");

            if (!is_dir("application/language/" . $values['language'])) {
                die("3");
            } else {
                $this->user->setLanguage($values['language']);

                Events::trigger('onSetLanguage', $this->user->getId(), $values['language']);
            }
        }

        $currentNickname = $this->user->getNickname();

        // Remove the nickname field if it wasn't changed
        if ($values['nickname'] == $currentNickname) {
            unset($values['nickname']);
        } else {
            if (strlen($values['nickname']) < 4 || strlen($values['nickname']) > 14) {
                die(lang("nickname_error", "ucp"));
            }

            if (!preg_match("/^[A-Za-z0-9]+$/", $values['nickname'])) {
                die(lang("nickname_error", "ucp"));
            }

            if ($this->internal_user_model->nicknameExists($values['nickname'])) {
                die("2");
            }
        }

        $this->settings_model->saveSettings($values);

        Events::trigger('onSaveSettingsAccount', $this->user->getId(), $values);

        die("1");
    }
}
