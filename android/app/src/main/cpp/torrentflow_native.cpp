
#include <libtorrent/version.hpp>
#include <libtorrent/session.hpp>
#include <libtorrent/magnet_uri.hpp>
#include <libtorrent/torrent_handle.hpp>
#include <libtorrent/torrent_status.hpp>
#include <libtorrent/error_code.hpp>
#include <libtorrent/alert.hpp>
#include <libtorrent/settings_pack.hpp>
#include <libtorrent/alert_types.hpp>
#include <libtorrent/storage_defs.hpp>

#include <memory>
#include <mutex>
#include <exception>
#include <cstdio>
#include <cstring>
#include <string>
#include <unordered_map>
#include <utility>
#include <sstream>
#include <vector>

#if defined(_WIN32)
#define TORRENTFLOW_EXPORT __declspec(dllexport)
#else
#define TORRENTFLOW_EXPORT __attribute__((visibility("default")))
#endif

namespace
{
    std::unique_ptr<libtorrent::session> g_session;

    std::unordered_map<int, libtorrent::torrent_handle> g_torrents;

    std::mutex g_session_mutex;

    int g_next_torrent_id = 1;

    struct StorageMoveResult {
    bool completed = false;
    bool success = false;
    std::string path;
    std::string error;
    };

    std::unordered_map<int, StorageMoveResult> g_storage_moves;

    void write_error(
        char* buffer,
        int buffer_size,
        const char* message
    )
    {
        if (buffer == nullptr || buffer_size <= 0)
            return;

        std::snprintf(
            buffer,
            static_cast<std::size_t>(buffer_size),
            "%s",
            message
        );
    }

    void clear_error(char* buffer, int buffer_size)
    {
        if (buffer != nullptr && buffer_size > 0)
            buffer[0] = '\0';
    }

    std::string json_escape(const std::string& value)
    {
        std::string result;

        for (unsigned char character : value)
        {
            switch (character)
            {
                case '"':
                    result += "\\\"";
                    break;

                case '\\':
                    result += "\\\\";
                    break;

                case '\b':
                    result += "\\b";
                    break;

                case '\f':
                    result += "\\f";
                    break;

                case '\n':
                    result += "\\n";
                    break;

                case '\r':
                    result += "\\r";
                    break;

                case '\t':
                    result += "\\t";
                    break;

                default:
                    if (character < 0x20)
                    {
                        char escaped[7];

                        std::snprintf(
                            escaped,
                            sizeof(escaped),
                            "\\u%04x",
                            character
                        );

                        result += escaped;
                    }
                    else
                    {
                        result += static_cast<char>(character);
                    }
                    break;
            }
        }

        return result;
    }

    const char* get_state_name(
        libtorrent::torrent_status::state_t state
    )
    {
        using torrent_status = libtorrent::torrent_status;

        switch (state)
        {
            case torrent_status::checking_files:
                return "checking_files";

            case torrent_status::downloading_metadata:
                return "downloading_metadata";

            case torrent_status::downloading:
                return "downloading";

            case torrent_status::finished:
                return "finished";

            case torrent_status::seeding:
                return "seeding";

            case torrent_status::checking_resume_data:
                return "checking_resume_data";

            default:
                return "unknown";
        }
    }

    // Find a torrent handle by its internal ID.
    libtorrent::torrent_handle* find_torrent(int torrent_id)
    {
        auto iterator = g_torrents.find(torrent_id);

        if (iterator == g_torrents.end())
            return nullptr;

        if (!iterator->second.is_valid())
            return nullptr;

        return &iterator->second;
    }
}

// Return the libtorrent version.
extern "C" TORRENTFLOW_EXPORT
int torrentflow_libtorrent_version()
{
    return LIBTORRENT_VERSION_NUM;
}

// Start the libtorrent session.
extern "C" TORRENTFLOW_EXPORT
int torrentflow_session_start(
    char* error_buffer,
    int error_buffer_size
)
{
    clear_error(error_buffer, error_buffer_size);

    std::lock_guard<std::mutex> lock(g_session_mutex);

    if (g_session != nullptr)
        return 1;

    try
    {
        libtorrent::settings_pack settings;
        settings.set_int(
            libtorrent::settings_pack::alert_mask,
            static_cast<int>(
                static_cast<libtorrent::alert_category_t::underlying_type>(
                    libtorrent::alert_category::storage
            )
        )
        );

        g_session = std::make_unique<libtorrent::session>(settings);

        return 1;
    }
    catch (const std::exception& exception)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            exception.what()
        );
        return 0;
    }
    catch (...)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            "Unknown error while starting libtorrent session."
        );
        return 0;
    }
}

// Check whether the session is running.
extern "C" TORRENTFLOW_EXPORT
int torrentflow_session_is_running()
{
    std::lock_guard<std::mutex> lock(g_session_mutex);

    return g_session != nullptr ? 1 : 0;
}

// Add a magnet link to the active session.
extern "C" TORRENTFLOW_EXPORT
int torrentflow_add_magnet(
    const char* magnet_link,
    const char* save_path,
    int* torrent_id_out,
    char* error_buffer,
    int error_buffer_size
)
{
    clear_error(error_buffer, error_buffer_size);

    if (torrent_id_out != nullptr)
        *torrent_id_out = 0;

    if (magnet_link == nullptr ||
        save_path == nullptr ||
        torrent_id_out == nullptr)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            "Magnet link, download path, or output ID is missing."
        );
        return 0;
    }

    if (std::strlen(magnet_link) == 0 ||
        std::strlen(save_path) == 0)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            "Magnet link and download path cannot be empty."
        );
        return 0;
    }

    std::lock_guard<std::mutex> lock(g_session_mutex);

    if (g_session == nullptr)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            "Libtorrent session is not running."
        );
        return 0;
    }

    try
    {
        libtorrent::error_code ec;

        auto params = libtorrent::parse_magnet_uri(
            std::string(magnet_link),
            ec
        );

        if (ec)
        {
            write_error(
                error_buffer,
                error_buffer_size,
                ec.message().c_str()
            );
            return 0;
        }

        params.save_path = save_path;

        auto handle = g_session->add_torrent(
            std::move(params),
            ec
        );

        if (ec)
        {
            write_error(
                error_buffer,
                error_buffer_size,
                ec.message().c_str()
            );
            return 0;
        }

        const int torrent_id = g_next_torrent_id++;

        g_torrents.emplace(torrent_id, std::move(handle));

        *torrent_id_out = torrent_id;

        return 1;
    }
    catch (const std::exception& exception)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            exception.what()
        );
        return 0;
    }
    catch (...)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            "Unknown error while adding magnet link."
        );
        return 0;
    }
}

// Retrieve information and progress for an individual torrent.
extern "C" TORRENTFLOW_EXPORT
int torrentflow_get_torrent_info(
    int torrent_id,
    char* output_buffer,
    int output_buffer_size,
    char* error_buffer,
    int error_buffer_size
)
{
    clear_error(error_buffer, error_buffer_size);

    if (output_buffer != nullptr && output_buffer_size > 0)
        output_buffer[0] = '\0';

    if (output_buffer == nullptr || output_buffer_size <= 0)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            "Invalid output buffer."
        );
        return 0;
    }

    std::lock_guard<std::mutex> lock(g_session_mutex);

    if (g_session == nullptr)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            "Libtorrent session is not running."
        );
        return 0;
    }

    auto* handle = find_torrent(torrent_id);

    if (handle == nullptr)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            "Torrent ID was not found or handle is invalid."
        );
        return 0;
    }

    try
    {
        const auto status = handle->status();
        const bool is_paused =
            static_cast<bool>(
                handle->flags() & libtorrent::torrent_flags::paused
            );
        const std::string escaped_name =
            json_escape(status.name);

        std::ostringstream json;

        json
            << "{"
            << "\"torrent_id\":" << torrent_id << ","
            << "\"name\":\"" << escaped_name << "\","
            << "\"has_metadata\":"
            << (status.has_metadata ? "true" : "false") << ","
            << "\"paused\":"
            << (is_paused ? "true" : "false") << ","
            << "\"total_size\":"
            << static_cast<long long>(status.total_wanted) << ","
            << "\"downloaded\":"
            << static_cast<long long>(status.total_wanted_done) << ","
            << "\"uploaded\":"
            << static_cast<long long>(status.total_upload) << ","
            << "\"progress\":"
            << status.progress << ","
            << "\"download_rate\":"
            << status.download_rate << ","
            << "\"upload_rate\":"
            << status.upload_rate << ","
            << "\"status\":\""
            << get_state_name(status.state)
            << "\""
            << "}";

        const std::string result = json.str();

        if (result.size() >=
            static_cast<std::size_t>(output_buffer_size))
        {
            write_error(
                error_buffer,
                error_buffer_size,
                "Output buffer is too small."
            );
            return 0;
        }

        std::snprintf(
            output_buffer,
            static_cast<std::size_t>(output_buffer_size),
            "%s",
            result.c_str()
        );

        return 1;
    }
    catch (const std::exception& exception)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            exception.what()
        );
        return 0;
    }
    catch (...)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            "Unknown error while retrieving torrent information."
        );
        return 0;
    }
}

// Pause an individual torrent.
extern "C" TORRENTFLOW_EXPORT
int torrentflow_pause_torrent(
    int torrent_id,
    char* error_buffer,
    int error_buffer_size
)
{
    clear_error(error_buffer, error_buffer_size);

    std::lock_guard<std::mutex> lock(g_session_mutex);

    if (g_session == nullptr)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            "Libtorrent session is not running."
        );
        return 0;
    }

    auto* handle = find_torrent(torrent_id);

    if (handle == nullptr)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            "Torrent ID was not found or handle is invalid."
        );
        return 0;
    }

    try
    {
    handle->unset_flags(libtorrent::torrent_flags::auto_managed);
    handle->pause();
    return 1;
    }
    catch (const std::exception& exception)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            exception.what()
        );
        return 0;
    }
    catch (...)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            "Unknown error while pausing torrent."
        );
        return 0;
    }
}

// Resume an individual torrent.
extern "C" TORRENTFLOW_EXPORT
int torrentflow_resume_torrent(
    int torrent_id,
    char* error_buffer,
    int error_buffer_size
)
{
    clear_error(error_buffer, error_buffer_size);

    std::lock_guard<std::mutex> lock(g_session_mutex);

    if (g_session == nullptr)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            "Libtorrent session is not running."
        );
        return 0;
    }

    auto* handle = find_torrent(torrent_id);

    if (handle == nullptr)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            "Torrent ID was not found or handle is invalid."
        );
        return 0;
    }

    try
    {
    handle->resume();

    return 1;
    }
    catch (const std::exception& exception)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            exception.what()
        );
        return 0;
    }
    catch (...)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            "Unknown error while resuming torrent."
        );
        return 0;
    }
}
// Remove a torrent from the active session.
// Downloaded files are preserved.
extern "C" TORRENTFLOW_EXPORT
int torrentflow_remove_torrent(
    int torrent_id,
    char* error_buffer,
    int error_buffer_size
)
{
    clear_error(error_buffer, error_buffer_size);

    std::lock_guard<std::mutex> lock(g_session_mutex);

    if (g_session == nullptr)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            "Libtorrent session is not running."
        );
        return 0;
    }

    auto* handle = find_torrent(torrent_id);

    if (handle == nullptr)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            "Torrent ID was not found or handle is invalid."
        );
        return 0;
    }

    try
    {
        // Remove the torrent from libtorrent.
        // This does not delete downloaded files.
        g_session->remove_torrent(*handle);

        // Remove its internal ID and handle from TorrentFlow.
        g_torrents.erase(torrent_id);

        g_storage_moves.erase(torrent_id);

        return 1;
    }
    catch (const std::exception& exception)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            exception.what()
        );
        return 0;
    }
    catch (...)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            "Unknown error while removing torrent."
        );
        return 0;
    }
}
// Remove a torrent and delete its downloaded files.
extern "C" TORRENTFLOW_EXPORT
int torrentflow_remove_torrent_and_delete_files(
    int torrent_id,
    char* error_buffer,
    int error_buffer_size
)
{
    clear_error(error_buffer, error_buffer_size);

    std::lock_guard<std::mutex> lock(g_session_mutex);

    if (g_session == nullptr)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            "Libtorrent session is not running."
        );
        return 0;
    }

    auto* handle = find_torrent(torrent_id);

    if (handle == nullptr)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            "Torrent ID was not found or handle is invalid."
        );
        return 0;
    }

    try
    {
        // Explicitly request deletion of downloaded files.
        g_session->remove_torrent(
            *handle,
            libtorrent::session_handle::delete_files
        );

        g_torrents.erase(torrent_id);

        return 1;
    }
    catch (const std::exception& exception)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            exception.what()
        );
        return 0;
    }
    catch (...)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            "Unknown error while removing torrent and deleting files."
        );
        return 0;
    }
}

extern "C" int torrentflow_move_torrent_storage(
    int torrent_id,
    const char* destination_path,
    char* error_buffer,
    int error_buffer_size
) {
    std::lock_guard<std::mutex> lock(g_session_mutex);

    try {
        clear_error(error_buffer, error_buffer_size);

        if (!g_session) {
            write_error(
                error_buffer,
                error_buffer_size,
                "Torrent session is not running."
            );
            return 0;
        }

        if (destination_path == nullptr || destination_path[0] == '\0') {
            write_error(
                error_buffer,
                error_buffer_size,
                "Destination path is empty."
            );
            return 0;
        }

        auto handle = find_torrent(torrent_id);

        if (!handle) {
            write_error(
                error_buffer,
                error_buffer_size,
                "Torrent not found."
            );
            return 0;
        }

        if (g_storage_moves.find(torrent_id) != g_storage_moves.end()
            && !g_storage_moves[torrent_id].completed) {
            write_error(
                error_buffer,
                error_buffer_size,
                "A storage move is already in progress."
            );
            return 0;
        }

        g_storage_moves[torrent_id] = StorageMoveResult{};

        handle->move_storage(
            std::string(destination_path),
            libtorrent::move_flags_t::fail_if_exist
        );

        return 1;
    }
    catch (const std::exception& e) {
        g_storage_moves.erase(torrent_id);

        write_error(
            error_buffer,
            error_buffer_size,
            e.what()
        );

        return 0;
    }
    catch (...) {
        g_storage_moves.erase(torrent_id);

        write_error(
            error_buffer,
            error_buffer_size,
            "Unknown error while starting storage move."
        );

        return 0;
    }
}

extern "C" int torrentflow_get_storage_move_status(
    int torrent_id,
    char* output_buffer,
    int output_buffer_size,
    char* error_buffer,
    int error_buffer_size
) {
    std::lock_guard<std::mutex> lock(g_session_mutex);

    try {
        clear_error(error_buffer, error_buffer_size);

        if (output_buffer == nullptr || output_buffer_size <= 0) {
            write_error(
                error_buffer,
                error_buffer_size,
                "Invalid output buffer."
            );
            return 0;
        }

        if (!g_session) {
            write_error(
                error_buffer,
                error_buffer_size,
                "Torrent session is not running."
            );
            return 0;
        }

        auto move_it = g_storage_moves.find(torrent_id);

        if (move_it == g_storage_moves.end()) {
            write_error(
                error_buffer,
                error_buffer_size,
                "No storage move found for this torrent."
            );
            return 0;
        }

        // Collect alerts generated by libtorrent.
        std::vector<libtorrent::alert*> alerts;
        g_session->pop_alerts(&alerts);

        // Check each alert and match it to the requested torrent.
        for (libtorrent::alert* alert : alerts) {

            if (auto* moved =
                libtorrent::alert_cast<libtorrent::storage_moved_alert>(alert)) {

                for (const auto& entry : g_torrents) {
                    if (entry.second == moved->handle) {
                        auto result = g_storage_moves.find(entry.first);

                        if (result != g_storage_moves.end()) {
                            result->second.completed = true;
                            result->second.success = true;
                            result->second.path = moved->storage_path();
                            result->second.error.clear();
                        }

                        break;
                    }
                }
            }
            else if (auto* failed =
                libtorrent::alert_cast<libtorrent::storage_moved_failed_alert>(alert)) {

                for (const auto& entry : g_torrents) {
                    if (entry.second == failed->handle) {
                        auto result = g_storage_moves.find(entry.first);

                        if (result != g_storage_moves.end()) {
                            result->second.completed = true;
                            result->second.success = false;
                            result->second.error = failed->error.message();
                        }

                        break;
                    }
                }
            }
        }

        const StorageMoveResult& result = move_it->second;

        std::ostringstream json;

        json << "{"
             << "\"torrent_id\":" << torrent_id << ","
             << "\"completed\":" << (result.completed ? "true" : "false") << ","
             << "\"success\":" << (result.success ? "true" : "false") << ","
             << "\"path\":\"" << json_escape(result.path) << "\","
             << "\"error\":\"" << json_escape(result.error) << "\""
             << "}";

        const std::string output = json.str();

        if (static_cast<int>(output.size()) >= output_buffer_size) {
            write_error(
                error_buffer,
                error_buffer_size,
                "Output buffer is too small."
            );
            return 0;
        }

        std::memcpy(
            output_buffer,
            output.c_str(),
            output.size() + 1
        );

        return 1;
    }
    catch (const std::exception& e) {
        write_error(error_buffer, error_buffer_size, e.what());
        return 0;
    }
    catch (...) {
        write_error(
            error_buffer,
            error_buffer_size,
            "Unknown error while checking storage move."
        );
        return 0;
    }
}
// Stop the libtorrent session.
extern "C" TORRENTFLOW_EXPORT
int torrentflow_session_stop(
    char* error_buffer,
    int error_buffer_size
)
{
    clear_error(error_buffer, error_buffer_size);

    std::lock_guard<std::mutex> lock(g_session_mutex);

    try
    {
        g_torrents.clear();
        g_storage_moves.clear();
        g_session.reset();
        g_next_torrent_id = 1;

        return 1;
    }
    
    catch (const std::exception& exception)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            exception.what()
        );
        return 0;
    }
    catch (...)
    {
        write_error(
            error_buffer,
            error_buffer_size,
            "Unknown error while stopping libtorrent session."
        );
        return 0;
    }
}
